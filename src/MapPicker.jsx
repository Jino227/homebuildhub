import { useEffect } from 'react'
import L from 'leaflet'
import { MapContainer, Marker, TileLayer, useMap, useMapEvents } from 'react-leaflet'
import { MapPin } from 'lucide-react'
import 'leaflet/dist/leaflet.css'

const pinIcon=L.divIcon({className:'hbh-map-pin',html:'<span>●</span>',iconSize:[24,24],iconAnchor:[12,12]})
const label=(en,ta,lang)=>lang==='ta'?ta:en

function MapClick({onChange}) {useMapEvents({click:event=>onChange([event.latlng.lat,event.latlng.lng])});return null}
function MapViewport({position}) {const map=useMap();useEffect(()=>{if(position)map.flyTo(position,14,{duration:.45})},[map,position]);return null}

export default function MapPicker({value,onChange,lang='ta'}) {
 const position=value||[8.1800,77.4300]
 const locate=()=>{if(!navigator.geolocation)return;navigator.geolocation.getCurrentPosition(p=>onChange([p.coords.latitude,p.coords.longitude]),()=>{}, {enableHighAccuracy:true,timeout:10000})}
 return <div className="map-picker"><MapContainer center={position} zoom={12} scrollWheelZoom={false}><TileLayer attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>' url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"/><MapClick onChange={onChange}/><MapViewport position={position}/><Marker position={position} icon={pinIcon} draggable eventHandlers={{dragend:e=>{const p=e.target.getLatLng();onChange([p.lat,p.lng])}}}/></MapContainer><div className="map-hint"><MapPin size={14}/><span>{label('Tap the map to pin your site. Drag the pin to adjust.','வரைபடத்தில் தட்டி தள இடத்தைப் பதியுங்கள். பினை இழுத்துச் சரிசெய்யலாம்.',lang)}<small>{position[0].toFixed(5)}, {position[1].toFixed(5)}</small></span><button type="button" onClick={locate}>{label('Use my location','தற்போதைய இடம்',lang)}</button></div></div>
}
