package com.comedorsolidario.service;

import com.comedorsolidario.model.Producto;
import java.text.Normalizer;
import java.util.*;

/** Lista de referencia para necesidades. No crea ni modifica productos de MySQL. */
public final class CatalogoNecesidadesService {
    private record Base(String clave,String nombre,String unidad,String... aliases) {}
    private static final List<Base> BASICOS=List.of(
        new Base("arroz","Arroz","kg"),
        new Base("azucar","Azúcar","kg"),
        new Base("aceite","Aceite vegetal","litros","Aceite"),
        new Base("agua","Agua potable envasada","litros","Agua","Agua potable"),
        new Base("lentejas","Lentejas","kg"),
        new Base("frejoles","Frejoles","kg","Frijoles"),
        new Base("menestras","Menestras (lentejas / frejoles)","kg","Menestras"),
        new Base("fideos","Fideos","kg"),
        new Base("avena","Avena","kg"),
        new Base("harina","Harina","kg","Harina de trigo"),
        new Base("sal","Sal","kg"),
        new Base("quinua","Quinua","kg"),
        new Base("papa","Papa","kg","Papas"),
        new Base("cebolla","Cebolla","kg"),
        new Base("zanahoria","Zanahoria","kg"),
        new Base("leche_fresca","Leche fresca","litros"),
        new Base("leche_evaporada","Leche evaporada","unidades"),
        new Base("conservas","Conservas de pescado","unidades","Atún en conserva")
    );

    public List<Map<String,Object>> listar(List<Producto> registrados) {
        List<Map<String,Object>> opciones=new ArrayList<>();
        Set<Integer> usados=new HashSet<>();
        for(Base base:BASICOS) {
            var coincidencias=registrados.stream().filter(p->coincide(base,p.getNombre())).toList();
            coincidencias.forEach(p->usados.add(p.getId()));
            Producto activo=coincidencias.stream().filter(p->"ACTIVO".equals(p.getEstado())).findFirst().orElse(null);
            // Una baja administrativa se respeta; no se reintroduce como referencia sin ID.
            if(activo==null && !coincidencias.isEmpty())continue;
            opciones.add(opcion(activo==null?"base:"+base.clave():String.valueOf(activo.getId()),
                activo==null?null:activo.getId(),base.nombre(),base.unidad(),"basicos"));
        }
        opciones.sort(Comparator.comparing(p->normalizar((String)p.get("nombre"))));
        for(Producto p:registrados)if("ACTIVO".equals(p.getEstado()) && !usados.contains(p.getId()))
            opciones.add(opcion(String.valueOf(p.getId()),p.getId(),p.getNombre(),p.getUnidad(),"registrados"));
        return opciones;
    }

    public Map<String,Object> seleccionar(String valor,List<Producto> registrados) {
        return listar(registrados).stream().filter(p->p.get("valor").equals(valor)).findFirst()
            .orElseThrow(()->new IllegalArgumentException("Selecciona un producto disponible o elige Otro producto."));
    }

    private Map<String,Object> opcion(String valor,Integer id,String nombre,String unidad,String grupo) {
        Map<String,Object> opcion=new LinkedHashMap<>();
        opcion.put("valor",valor);opcion.put("productoId",id);opcion.put("nombre",nombre);
        opcion.put("unidad",unidad);opcion.put("grupo",grupo);opcion.put("estado","ACTIVO");return opcion;
    }
    private boolean coincide(Base base,String nombre) {
        String normal=normalizar(nombre);
        return normal.equals(normalizar(base.nombre())) || Arrays.stream(base.aliases()).anyMatch(a->normal.equals(normalizar(a)));
    }
    private String normalizar(String texto) {
        return Normalizer.normalize(texto==null?"":texto,Normalizer.Form.NFD).replaceAll("\\p{M}","")
            .trim().replaceAll("\\s+"," ").toLowerCase(Locale.ROOT);
    }
}
