package com.comedorsolidario.service;

import java.util.*;

/** Presenta el estado persistido y los pasos pendientes sin registrar entregas ni inventar avisos. */
public final class ResumenEntregasService {
    public Map<String,Object> preparar(List<Map<String,Object>> donaciones, List<Map<String,Object>> incidencias) {
        Map<String,Integer> resumen = new LinkedHashMap<>();
        for (String grupo : List.of("todas","revisar","espera","recibir","recibidas","cerradas","incidencias")) resumen.put(grupo,0);
        Set<Object> abiertas = new HashSet<>();
        for (var incidencia : incidencias) if ("ABIERTA".equals(incidencia.get("estado"))) {
            abiertas.add(incidencia.get("donacion_id"));
            resumen.merge("incidencias",1,Integer::sum);
        }
        List<Map<String,Object>> entregas = new ArrayList<>();
        for (var original : donaciones) {
            var d = new LinkedHashMap<>(original);
            String estado = String.valueOf(d.get("estado"));
            String modalidad = String.valueOf(d.get("modalidad"));
            boolean vigente = verdadero(d.get("activo"));
            boolean aceptada = vigente && List.of("ACEPTADA","PROGRAMADA").contains(estado);
            boolean ingreso = verdadero(d.get("ingreso_acopio")), salida = verdadero(d.get("salida_acopio"));
            boolean transporteListo = switch (modalidad) {
                case "DIRECTA" -> true;
                case "RECOJO" -> "RECOGIDO".equals(d.get("estado_recojo"));
                case "ACOPIO" -> salida;
                default -> false;
            };
            String grupo, siguiente;
            if (d.get("recepcion_id") != null || "ENTREGADA".equals(estado)) {
                grupo="recibidas";
                siguiente=d.get("recepcion_id") != null ? "Recepción registrada. Puedes consultar la cantidad y la constancia."
                        : "Entrega del historial anterior; no tiene una constancia de recepción registrada.";
            } else if (!vigente || List.of("RECHAZADA","CANCELADA","INCUMPLIDA").contains(estado)) {
                grupo="cerradas"; siguiente="Este aporte está cerrado y se conserva para consulta.";
            } else if ("PENDIENTE".equals(estado)) {
                grupo="revisar"; siguiente="El comedor debe revisar lo ofrecido y aceptar o rechazar con un motivo.";
            } else if (aceptada && transporteListo) {
                grupo="recibir"; siguiente="Cuando el aporte llegue al comedor, su responsable registra la cantidad recibida y la referencia de la constancia.";
            } else {
                grupo="espera";
                siguiente="RECOJO".equals(modalidad)
                        ? "El administrador coordina el recojo. Primero debe quedar registrado que el equipo recogió físicamente el aporte."
                        : "ACOPIO".equals(modalidad) && !ingreso
                            ? "Falta registrar el ingreso del aporte al punto de acopio. El administrador coordina este paso."
                            : "ACOPIO".equals(modalidad)
                                ? "El aporte está en acopio. Falta que el administrador registre su salida hacia el comedor."
                                : "Consulta la coordinación del aporte antes de registrar su recepción.";
            }
            d.put("categoria",grupo);
            d.put("siguientePaso",siguiente);
            d.put("etiquetaEstado",switch(grupo) {
                case "revisar" -> "Por revisar";
                case "espera" -> "En coordinación";
                case "recibir" -> "Por confirmar recepción";
                case "recibidas" -> d.get("recepcion_id")==null ? "Entrega histórica" : "PARCIAL".equals(d.get("resultado")) ? "Recibida parcialmente" : "Recepción registrada";
                default -> !vigente ? "Inactiva" : "RECHAZADA".equals(estado) ? "Rechazada" : "INCUMPLIDA".equals(estado) ? "Entrega incumplida" : "Cancelada";
            });
            d.put("etiquetaModalidad",switch(modalidad) {
                case "DIRECTA" -> "Entrega directa en el comedor";
                case "ACOPIO" -> "Entrega a través de un punto de acopio";
                case "RECOJO" -> "Recojo coordinado por el administrador";
                default -> modalidad;
            });
            d.put("puedeRecibir",aceptada && transporteListo && d.get("recepcion_id")==null);
            d.put("puedeCancelar",vigente && List.of("PENDIENTE","ACEPTADA").contains(estado) && !ingreso && !salida);
            d.put("puedeIngresarAcopio",aceptada && "ACOPIO".equals(modalidad) && !ingreso);
            d.put("puedeSalirAcopio",aceptada && "ACOPIO".equals(modalidad) && ingreso && !salida);
            d.put("incidenciaAbierta",abiertas.contains(d.get("id")));
            d.put("incidencias",incidencias.stream().filter(i->Objects.equals(i.get("donacion_id"),d.get("id"))).toList());
            d.put("paso",switch(grupo) {case "revisar" -> 1;case "espera" -> 2;case "recibir" -> 3;case "recibidas" -> 4;default -> 0;});
            resumen.merge(grupo,1,Integer::sum);resumen.merge("todas",1,Integer::sum);
            entregas.add(d);
        }
        resumen.put("enCurso",resumen.get("espera")+resumen.get("recibir"));
        resumen.put("problemas",abiertas.size());
        return Map.of("entregas",entregas,"resumenEntregas",resumen);
    }

    private boolean verdadero(Object valor) {
        return Boolean.TRUE.equals(valor) || valor instanceof Number n && n.intValue()!=0;
    }
}
