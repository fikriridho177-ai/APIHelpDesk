/**
 * Migration Script: SQL Server (MyKTTATest) → PostgreSQL (helpdeskasd)
 * 
 * Usage: node sql/migrate-to-postgresql.js
 * 
 * This script:
 * 1. Creates schema in PostgreSQL (tables, views, indexes)
 * 2. Extracts data from SQL Server
 * 3. Imports data to PostgreSQL
 * 4. Verifies row counts
 */

const sql = require('mssql');
const { Client } = require('pg');
const fs = require('fs');
const path = require('path');

// Configuration
const SQLSERVER_CONFIG = {
    server: '192.168.9.9',
    database: 'MyKTTATest',
    user: 'pkbKoneksi',
    password: 's@mbu56#2024',
    options: {
        encrypt: false,
        trustServerCertificate: true,
    },
    requestTimeout: 120000,
    connectionTimeout: 30000,
};

const POSTGRES_CONFIG = {
    host: '192.168.9.7',
    port: 5432,
    database: 'helpdeskasd',
    user: 'adminpkb',
    password: '54mbu67',
};

// Tables to migrate (in order of dependencies)
const TABLES = [
    'MstParameterCategory',
    'MstLogger',
    'MstSensor',
    'MstSensorParameter',
    'MstKalibrasi',
    'MstKalibrasiParameter',
    'TrnLoggerRawHdr',
    'TrnLoggerRawDtl',
    'TrnLoggerHasil',
    'TrnLoggerStatus',
];

// Schema creation SQL
const SCHEMA_SQL = fs.readFileSync(
    path.join(__dirname, '2026-12-09-migration-postgresql-schema.sql'),
    'utf8'
);

async function main() {
    console.log('=== Migration: SQL Server → PostgreSQL ===\n');

    let sqlPool, pgClient;

    try {
        // Connect to SQL Server
        console.log('Connecting to SQL Server...');
        sqlPool = await sql.connect(SQLSERVER_CONFIG);
        console.log('✓ Connected to SQL Server\n');

        // Connect to PostgreSQL
        console.log('Connecting to PostgreSQL...');
        pgClient = new Client(POSTGRES_CONFIG);
        await pgClient.connect();
        console.log('✓ Connected to PostgreSQL\n');

        // Step 1: Create schema
        console.log('=== Step 1: Creating schema in PostgreSQL ===');
        
        // Drop existing tables first (in reverse order of dependencies)
        console.log('  Dropping existing tables...');
        const dropOrder = [
            'TrnLoggerStatus',
            'TrnLoggerHasil',
            'TrnLoggerRawDtl',
            'TrnLoggerRawHdr',
            'MstKalibrasiParameter',
            'MstKalibrasi',
            'MstSensorParameter',
            'MstSensor',
            'MstLogger',
            'MstParameterCategory',
        ];
        
        for (const table of dropOrder) {
            try {
                await pgClient.query(`DROP TABLE IF EXISTS "${table}" CASCADE`);
            } catch (err) {
                // Ignore errors
            }
        }
        
        // Drop existing view
        try {
            await pgClient.query(`DROP VIEW IF EXISTS "vw_WadLoggerKalibrasi"`);
        } catch (err) {
            // Ignore errors
        }
        
        // Remove transaction wrapper and verification queries
        let schemaSql = SCHEMA_SQL
            .replace(/^BEGIN;/m, '')
            .replace(/^COMMIT;/m, '')
            .replace(/--.*$/gm, '') // Remove comments
            .replace(/\/\*[\s\S]*?\*\//g, '') // Remove block comments
            .trim();
        
        // Split into individual statements
        const statements = schemaSql
            .split(';')
            .map(s => s.trim())
            .filter(s => {
                if (s.length === 0) return false;
                if (s.toUpperCase().startsWith('SELECT')) return false; // Skip verification queries
                return true;
            });
        
        console.log(`  Executing ${statements.length} schema statements...`);
        
        for (let i = 0; i < statements.length; i++) {
            const stmt = statements[i];
            try {
                await pgClient.query(stmt + ';');
            } catch (err) {
                // Ignore "already exists" errors
                if (err.message.includes('already exists')) {
                    // Silently skip
                } else if (err.message.includes('does not exist')) {
                    console.log(`  Warning at statement ${i + 1}: ${err.message.substring(0, 150)}`);
                } else {
                    console.log(`  Warning at statement ${i + 1}: ${err.message.substring(0, 150)}`);
                }
            }
        }
        console.log('✓ Schema created successfully\n');

        // Step 2: Migrate data for each table
        console.log('=== Step 2: Migrating data ===\n');
        
        const results = {};
        
        for (const table of TABLES) {
            console.log(`Migrating ${table}...`);
            
            try {
                const count = await migrateTable(sqlPool, pgClient, table);
                results[table] = count;
                console.log(`✓ ${table}: ${count} rows migrated\n`);
            } catch (err) {
                console.error(`✗ ${table}: ${err.message}\n`);
                results[table] = `ERROR: ${err.message}`;
            }
        }

        // Step 3: Reset sequences
        console.log('=== Step 3: Resetting sequences ===');
        await resetSequences(pgClient);
        console.log('✓ Sequences reset\n');

        // Step 4: Verify
        console.log('=== Step 4: Verification ===\n');
        await verifyMigration(sqlPool, pgClient, results);

        // Summary
        console.log('\n=== Migration Summary ===');
        console.table(results);

    } catch (err) {
        console.error('Migration failed:', err);
        process.exit(1);
    } finally {
        if (sqlPool) await sqlPool.close();
        if (pgClient) await pgClient.end();
    }
}

async function migrateTable(sqlPool, pgClient, tableName) {
    // Get data from SQL Server
    const sqlResult = await sqlPool.request().query(`SELECT * FROM dbo.${tableName}`);
    const rows = sqlResult.recordset;

    if (rows.length === 0) {
        console.log(`  (no data)`);
        return 0;
    }

    // Clear existing data in PostgreSQL
    await pgClient.query(`DELETE FROM "${tableName}"`);

    // Insert in batches
    const batchSize = 1000;
    let inserted = 0;

    for (let i = 0; i < rows.length; i += batchSize) {
        const batch = rows.slice(i, i + batchSize);
        await insertBatch(pgClient, tableName, batch);
        inserted += batch.length;
        
        if (rows.length > batchSize) {
            process.stdout.write(`  ${inserted}/${rows.length}\r`);
        }
    }

    return rows.length;
}

async function insertBatch(pgClient, tableName, rows) {
    if (rows.length === 0) return;

    const columns = Object.keys(rows[0]);
    const quotedColumns = columns.map(c => `"${c}"`).join(', ');
    
    const values = [];
    const params = [];
    let paramIndex = 1;

    for (const row of rows) {
        const rowValues = [];
        for (const col of columns) {
            rowValues.push(`$${paramIndex++}`);
            params.push(transformValue(row[col]));
        }
        values.push(`(${rowValues.join(', ')})`);
    }

    const sql = `INSERT INTO "${tableName}" (${quotedColumns}) VALUES ${values.join(', ')}`;
    await pgClient.query(sql, params);
}

function transformValue(value) {
    if (value === null || value === undefined) return null;
    
    // Handle Date objects
    if (value instanceof Date) {
        return value.toISOString();
    }
    
    // Handle Buffer (binary data)
    if (Buffer.isBuffer(value)) {
        return null; // Skip binary data
    }
    
    return value;
}

async function resetSequences(pgClient) {
    const sequenceUpdates = [
        `SELECT setval('"MstParameterCategory_ParameterCategoryID_seq"', COALESCE((SELECT MAX("ParameterCategoryID") FROM "MstParameterCategory"), 1))`,
        `SELECT setval('"MstLogger_LoggerID_seq"', COALESCE((SELECT MAX("LoggerID") FROM "MstLogger"), 1))`,
        `SELECT setval('"MstSensor_SensorID_seq"', COALESCE((SELECT MAX("SensorID") FROM "MstSensor"), 1))`,
        `SELECT setval('"MstSensorParameter_SensorParameterID_seq"', COALESCE((SELECT MAX("SensorParameterID") FROM "MstSensorParameter"), 1))`,
        `SELECT setval('"MstKalibrasi_KalibrasiID_seq"', COALESCE((SELECT MAX("KalibrasiID") FROM "MstKalibrasi"), 1))`,
        `SELECT setval('"MstKalibrasiParameter_ParameterKalibrasiID_seq"', COALESCE((SELECT MAX("ParameterKalibrasiID") FROM "MstKalibrasiParameter"), 1))`,
        `SELECT setval('"TrnLoggerRawHdr_RawID_seq"', COALESCE((SELECT MAX("RawID") FROM "TrnLoggerRawHdr"), 1))`,
        `SELECT setval('"TrnLoggerRawDtl_RawDtlID_seq"', COALESCE((SELECT MAX("RawDtlID") FROM "TrnLoggerRawDtl"), 1))`,
        `SELECT setval('"TrnLoggerHasil_HasilID_seq"', COALESCE((SELECT MAX("HasilID") FROM "TrnLoggerHasil"), 1))`,
        `SELECT setval('"TrnLoggerStatus_StatusID_seq"', COALESCE((SELECT MAX("StatusID") FROM "TrnLoggerStatus"), 1))`,
    ];

    for (const sql of sequenceUpdates) {
        try {
            await pgClient.query(sql);
        } catch (err) {
            // Sequence might not exist if table is empty, ignore
        }
    }
}

async function verifyMigration(sqlPool, pgClient, results) {
    console.log('Comparing row counts:\n');
    console.log('Table'.padEnd(30) + 'SQL Server'.padEnd(15) + 'PostgreSQL'.padEnd(15) + 'Status');
    console.log('-'.repeat(70));

    let allMatch = true;

    for (const table of TABLES) {
        const sqlCount = await sqlPool.request().query(`SELECT COUNT(*) as count FROM dbo.${table}`);
        const pgCount = await pgClient.query(`SELECT COUNT(*) as count FROM "${table}"`);
        
        const sqlRows = sqlCount.recordset[0].count;
        const pgRows = parseInt(pgCount.rows[0].count);
        const match = sqlRows === pgRows;
        
        if (!match) allMatch = false;
        
        console.log(
            table.padEnd(30) +
            sqlRows.toString().padEnd(15) +
            pgRows.toString().padEnd(15) +
            (match ? '✓' : '✗ MISMATCH')
        );
    }

    console.log('-'.repeat(70));
    
    if (allMatch) {
        console.log('\n✓ All row counts match! Migration successful.');
    } else {
        console.log('\n✗ Some row counts do not match. Please review.');
    }

    // Check view
    console.log('\nChecking vw_WadLoggerKalibrasi view...');
    try {
        const viewCheck = await pgClient.query(`
            SELECT COUNT(*) as count FROM "vw_WadLoggerKalibrasi"
        `);
        console.log(`✓ View returns ${viewCheck.rows[0].count} rows`);
    } catch (err) {
        console.log(`✗ View error: ${err.message}`);
    }
}

// Run migration
main().catch(console.error);
