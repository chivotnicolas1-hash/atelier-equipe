// L'identifiant reste stable même si le nom du poste est personnalisé.
export function stationVehicle135(station:{id:string}){return station.id==='mecalegere'?'van' as const:'car' as const}
