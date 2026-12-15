import { createHash } from 'node:crypto'
import { readFileSync } from 'node:fs'
import { pathToFileURL } from 'node:url'

const srids = new Map([
  ['urn:ogc:def:crs:OGC:1.3:CRS84', 4326],
  ['urn:ogc:def:crs:EPSG::32648', 32648],
])

export function prepareSource(bytes) {
  const collection = JSON.parse(new TextDecoder('utf-8', { fatal: true }).decode(bytes))
  if (collection?.type !== 'FeatureCollection' || !Array.isArray(collection.features)) {
    throw new Error('Dokumen harus berupa GeoJSON FeatureCollection.')
  }
  const srid = srids.get(collection.crs?.properties?.name)
  if (!srid) throw new Error('CRS GeoJSON harus mendeklarasikan CRS84 atau EPSG:32648.')

  return {
    srid,
    sha256: createHash('sha256').update(bytes).digest('hex'),
    hex: bytes.toString('hex'),
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try {
    const paths = process.argv.slice(2)
    if (paths.length !== 3) throw new Error('Berikan tiga path GeoJSON dalam urutan RSUP GHS RSTM.')
    const rows = ['RSUP', 'GHS', 'RSTM'].map((company, index) => {
      const { srid, sha256, hex } = prepareSource(readFileSync(paths[index]))
      return `('${company}', '${sha256}', ${srid}, convert_from(decode('${hex}', 'hex'), 'UTF8')::json)`
    })
    const sql = readFileSync(new URL('./persil-staging.sql', import.meta.url), 'utf8')
    process.stdout.write(sql.replace('/* source rows */', rows.join(',\n')))
  } catch (error) {
    process.stderr.write(`${error.message}\n`)
    process.exitCode = 1
  }
}
