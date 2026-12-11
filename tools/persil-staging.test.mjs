import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { createHash } from 'node:crypto'
import { readFileSync } from 'node:fs'
import { test } from 'node:test'
import { fileURLToPath } from 'node:url'
import { prepareSource } from './persil-staging.mjs'

const candidate = (crs) => Buffer.from(JSON.stringify({
  type: 'FeatureCollection',
  crs: { type: 'name', properties: { name: crs } },
  features: [{ type: 'Feature', geometry: null, properties: { Persil: 'a', other: "a'$" } }],
}))

test('keeps original bytes and derives the source SRID from the declared CRS', () => {
  for (const [crs, srid] of [
    ['urn:ogc:def:crs:OGC:1.3:CRS84', 4326],
    ['urn:ogc:def:crs:EPSG::32648', 32648],
  ]) {
    const bytes = candidate(crs)
    const source = prepareSource(bytes)
    assert.equal(source.srid, srid)
    assert.equal(source.sha256, createHash('sha256').update(bytes).digest('hex'))
    assert.deepEqual(Buffer.from(source.hex, 'hex'), bytes)
  }
})

test('rejects an unknown CRS or a non-collection document', () => {
  assert.throws(() => prepareSource(candidate('EPSG:3857')), /CRS/)
  assert.throws(() => prepareSource(Buffer.from('{"type":"Feature"}')), /FeatureCollection/)
})

test('all three bundled candidates are accepted with their expected SRIDs', () => {
  for (const [file, srid] of [['persil-rsup', 4326], ['persil-GHS', 32648], ['persil-rstm', 32648]]) {
    const url = new URL(`../../MyHelpDesk/src/features/webgis/assets/${file}.geojson`, import.meta.url)
    assert.equal(prepareSource(readFileSync(url)).srid, srid)
  }
})

test('CLI embeds all three sources and emits a temporary, rolled-back import', () => {
  const paths = ['persil-rsup', 'persil-GHS', 'persil-rstm'].map(file =>
    fileURLToPath(new URL(`../../MyHelpDesk/src/features/webgis/assets/${file}.geojson`, import.meta.url)),
  )
  const cli = fileURLToPath(new URL('./persil-staging.mjs', import.meta.url))
  const sql = execFileSync(process.execPath, [cli, ...paths], { encoding: 'utf8', maxBuffer: 32 * 1024 * 1024 })
  const sources = [...sql.matchAll(/\('(RSUP|GHS|RSTM)', '([a-f0-9]{64})', (4326|32648), convert_from\(decode\('([a-f0-9]+)'/g)]
  assert.deepEqual(sources.map(match => [match[1], match[3]]), [
    ['RSUP', '4326'], ['GHS', '32648'], ['RSTM', '32648'],
  ])
  for (const [index, match] of sources.entries()) {
    assert.deepEqual(Buffer.from(match[4], 'hex'), readFileSync(paths[index]))
  }
  assert.match(sql, /CREATE TEMP TABLE persil_candidate/)
  assert.match(sql, /ROLLBACK;\s*$/)
})
