<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="titulo" value="Realizar donación"/>
<%@ include file="/views/common/header.jspf" %>
<div class="page-heading">
    <p class="eyebrow">Un nuevo aporte</p>
    <h1>Registra tu donación</h1>
    <p class="text-secondary">Sigue los 3 pasos: elige el comedor y la categoría, selecciona el producto y define cómo lo entregarás.</p>
</div>
<c:choose>
    <c:when test="${empty comedores}">
        <div class="alert alert-info">No hay comedores activos. <a href="${ctx}/donante/dashboard">Volver a mi panel</a></div>
    </c:when>
    <c:otherwise>
        <form method="post" action="${ctx}/donante/donaciones/nueva" class="row g-4" id="formRealizarDonacion">
            <input type="hidden" name="csrf" value="${sessionScope.csrf}">

            <div class="col-12" id="contenedor-donaciones" data-limite="${limiteLote}">
                <%-- Catálogo completo (fuera de los bloques para que no se duplique al agregar donaciones). --%>
                <template id="catalogoProductosDonacion">
                    <c:forEach var="prod" items="${productos}">
                        <option value="${fn:escapeXml(prod.nombre)}" data-id="${prod.id}" data-unidad="${prod.unidad}" data-cat="${prod.categoria}"></option>
                    </c:forEach>
                    <option value="Otros (especificar otro producto)" data-id="OTRO" data-unidad="" data-cat="TODOS"></option>
                </template>
                <div class="donacion-bloque donation-step" data-donacion-item>
                    <div class="d-flex justify-content-between align-items-center mb-3 donacion-bloque-header" hidden>
                        <h2 class="h5 mb-0" data-donacion-titulo>Donación #1</h2>
                        <button type="button" class="btn btn-outline-danger btn-sm" data-quitar-donacion hidden>Quitar</button>
                    </div>

                    <div class="donation-step-header">
                        <span class="donation-step-num">1</span>
                        <div>
                            <h2 class="h5 mb-0">Comedor y categoría del aporte</h2>
                            <small class="text-secondary">Elige a quién ayudas y qué tipo de aporte realizarás.</small>
                        </div>
                    </div>

                    <div class="row g-3 mb-4">
                        <div class="col-12">
                            <label class="form-label" for="comedorId">Comedor destinatario</label>
                            <select class="form-select" id="comedorId" name="comedorId" required>
                                <option value="">Selecciona un comedor</option>
                                <c:forEach var="c" items="${comedores}">
                                    <option value="${c.id}" ${(param.comedorId) == c.id ? 'selected' : ''}><c:out value="${c.nombre}"/> · <c:out value="${c.distrito}"/></option>
                                </c:forEach>
                            </select>
                        </div>

                        <div class="col-12">
                            <label class="form-label d-block" for="tipo">Categoría de donación</label>
                            <div class="choice-pills mb-2" role="group" aria-label="Categoría de donación">
                                <button type="button" class="choice-pill is-active" data-tipo-btn="ALIMENTOS">Alimentos</button>
                                <button type="button" class="choice-pill" data-tipo-btn="UTENSILIOS">Utensilios</button>
                                <button type="button" class="choice-pill" data-tipo-btn="DINERO">Dinero (Soles)</button>
                                <button type="button" class="choice-pill" data-tipo-btn="OTROS">Otros</button>
                            </div>
                            <select class="form-select visually-hidden" id="tipo" name="tipo" data-tipo-cantidad required tabindex="-1" aria-hidden="true">
                                <option value="ALIMENTOS" ${(param.tipo) == 'ALIMENTOS' ? 'selected' : ''}>Alimentos</option>
                                <option value="UTENSILIOS" ${(param.tipo) == 'UTENSILIOS' ? 'selected' : ''}>Utensilios</option>
                                <option value="DINERO" ${(param.tipo) == 'DINERO' ? 'selected' : ''}>Dinero</option>
                                <option value="OTROS" ${(param.tipo) == 'OTROS' ? 'selected' : ''}>Otros</option>
                            </select>
                        </div>
                    </div>

                    <div class="donation-step-header pt-3 border-top">
                        <span class="donation-step-num">2</span>
                        <div>
                            <h2 class="h5 mb-0">Producto y cantidad</h2>
                            <small class="text-secondary">Selecciona un producto del catálogo o escribe uno propio en Otros.</small>
                        </div>
                    </div>

                    <div class="row g-3">
                        <div class="col-12" data-contenedor-producto>
                            <label class="form-label d-block" for="productoNombreInput">Catálogo rápido por categoría</label>
                            <div class="choice-pills mb-2" data-productos-chips>
                                <c:forEach var="prod" items="${productos}">
                                    <button type="button" class="choice-pill" data-prod-chip data-cat="${prod.categoria}" data-nombre="${fn:escapeXml(prod.nombre)}">
                                        <c:out value="${prod.nombre}"/> <small>(<c:out value="${prod.unidad}"/>)</small>
                                    </button>
                                </c:forEach>
                                <button type="button" class="choice-pill" data-prod-chip data-cat="TODOS" data-nombre="Otros (especificar otro producto)">+ Otro producto</button>
                            </div>
                            <p class="small text-secondary mb-2" data-sin-productos-categoria hidden>Aún no hay productos de esta categoría en el catálogo. Usa <strong>+ Otro producto</strong> para escribirlo.</p>
                            <input class="form-control" list="listaProductosCatalogo" id="productoNombreInput" name="productoNombreInput" data-producto-input placeholder="O escribe aquí para buscar en la categoría elegida..." autocomplete="off" value='<c:out value="${param.productoNombreInput}"/>'>
                            <input type="hidden" name="productoSeleccionado" data-producto-id-hidden value='<c:out value="${param.productoSeleccionado}"/>'>
                            <%-- El JavaScript llena esta lista solo con los productos de la categoría elegida. --%>
                            <datalist id="listaProductosCatalogo"></datalist>
                        </div>

                        <div class="col-12" data-seccion-otro-producto hidden>
                            <div class="p-3 rounded border bg-light">
                                <label class="form-label" for="otroProducto">Nombre del producto o artículo</label>
                                <input class="form-control" id="otroProducto" name="otroProducto" type="text" maxlength="100" data-input-otro-producto placeholder="Ej. Frazadas, ollas medianas, menestras..." value='<c:out value="${param.otroProducto}"/>'>
                                <small class="text-secondary">Escribe libremente el artículo y elige su unidad de medida abajo.</small>
                            </div>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label" for="cantidad" data-label-cantidad>Cantidad (máx. ${param.unidad == 'soles' ? '5,000' : '500'})</label>
                            <input class="form-control" id="cantidad" name="cantidad" type="number" data-input-cantidad min="0.01" max="${param.unidad == 'soles' ? '5000' : '500'}" step="0.01" required value='<c:out value="${param.cantidad}"/>'>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label" for="unidad">Unidad de medida</label>
                            <select class="form-select" id="unidad" name="unidad" data-unidad-cantidad required>
                                <option value="kg" ${(param.unidad) == 'kg' ? 'selected' : ''}>Kg</option>
                                <option value="litros" ${(param.unidad) == 'litros' ? 'selected' : ''}>Litros</option>
                                <option value="unidades" ${(param.unidad) == 'unidades' ? 'selected' : ''}>Unidades</option>
                                <option value="cajas" ${(param.unidad) == 'cajas' ? 'selected' : ''}>Cajas</option>
                                <option value="soles" ${(param.unidad) == 'soles' ? 'selected' : ''}>Soles</option>
                            </select>
                            <small class="form-text text-secondary" data-ayuda-unidad>Se autocompleta con el producto seleccionado.</small>
                        </div>

                        <div class="col-12">
                            <label class="form-label" for="descripcion">Detalles adicionales (opcional)</label>
                            <textarea class="form-control" id="descripcion" name="descripcion" rows="2" maxlength="900" placeholder="Ej. Marca, estado del empaque, fecha de vencimiento aproximada..."><c:out value="${param.descripcion}"/></textarea>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-12">
                <c:choose>
                    <c:when test="${puedeDonarMultiple}">
                        <div class="panel d-flex flex-wrap justify-content-between align-items-center gap-2 py-3">
                            <span class="small text-secondary">Ya tienes <strong>${totalDonacionesPrevias}</strong> donación(es) previa(s). Puedes agregar hasta <strong>${limiteLote}</strong> donaciones en esta misma solicitud.</span>
                            <button type="button" class="btn btn-outline-primary btn-sm" id="btnAgregarDonacion">+ Agregar otra donación</button>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <p class="small text-secondary mb-0">Luego de tu primera donación podrás registrar múltiples aportes en una sola solicitud.</p>
                    </c:otherwise>
                </c:choose>
            </div>

            <div class="col-12">
                <div class="donation-step">
                    <div class="donation-step-header">
                        <span class="donation-step-num">3</span>
                        <div>
                            <h2 class="h5 mb-0">¿Cómo entregarás tu aporte?</h2>
                            <small class="text-secondary">El comedor confirmará la cantidad recibida y emitirá una constancia.</small>
                        </div>
                    </div>

                    <div class="choice-pills mb-3" role="group" aria-label="Modalidad de entrega">
                        <button type="button" class="choice-pill is-active" data-modalidad-btn="DIRECTA">Entrega directa al comedor</button>
                        <button type="button" class="choice-pill" data-modalidad-btn="ACOPIO">Dejar en punto de acopio</button>
                        <button type="button" class="choice-pill" data-modalidad-btn="RECOJO">Solicitar recojo a domicilio</button>
                    </div>
                    <select class="form-select visually-hidden" name="modalidad" id="modalidad" required tabindex="-1" aria-hidden="true">
                        <option value="DIRECTA">Entrega directa al comedor</option>
                        <option value="ACOPIO" ${param.modalidad == 'ACOPIO' ? 'selected' : ''}>Dejar en un punto de acopio</option>
                        <option value="RECOJO" ${param.modalidad == 'RECOJO' ? 'selected' : ''}>Solicitar recojo a domicilio</option>
                    </select>

                    <fieldset class="mt-3 p-3 rounded border bg-light" data-modalidad="ACOPIO">
                        <legend class="h6 mb-2">Selecciona el punto de acopio</legend>
                        <select name="puntoAcopioId" class="form-select mb-2" aria-label="Punto de acopio">
                            <option value="">Selecciona un punto</option>
                            <c:forEach var="p" items="${puntos}">
                                <option value="${p.id}" ${param.puntoAcopioId == p.id ? 'selected' : ''}><c:out value="${p.nombre}"/> · <c:out value="${p.direccion}"/> · <c:out value="${p.distrito}"/> · <c:out value="${p.horarios}"/></option>
                            </c:forEach>
                        </select>
                        <a class="small" href="${ctx}/acopio/puntos" target="_blank" rel="noopener">Ver dirección, horarios y características</a>
                    </fieldset>

                    <fieldset class="mt-3 p-3 rounded border bg-light" data-modalidad="RECOJO">
                        <legend class="h6 mb-1">Datos para solicitar recojo a domicilio</legend>
                        <p class="small text-secondary mb-3">La disponibilidad será evaluada por logística. Enviar la solicitud no confirma el recojo.</p>
                        <div class="row g-3">
                            <div class="col-md-6"><label class="form-label" for="direccion">Dirección</label><input class="form-control" id="direccion" name="direccion" type="text" maxlength="200" value='<c:out value="${param.direccion}"/>'></div>
                            <div class="col-md-6"><label class="form-label" for="provincia">Provincia</label><input class="form-control" id="provincia" name="provincia" type="text" maxlength="100" value='<c:out value="${param.provincia}"/>'></div>
                            <div class="col-md-6"><label class="form-label" for="distrito">Distrito</label><input class="form-control" id="distrito" name="distrito" type="text" maxlength="100" value='<c:out value="${param.distrito}"/>'></div>
                            <div class="col-md-6"><label class="form-label" for="zona">Zona</label><input class="form-control" id="zona" name="zona" type="text" maxlength="80" value='<c:out value="${param.zona}"/>'></div>
                            <div class="col-md-6"><label class="form-label" for="referencia">Referencia</label><input class="form-control" id="referencia" name="referencia" type="text" maxlength="250" value='<c:out value="${param.referencia}"/>'></div>
                            <div class="col-md-6"><label class="form-label" for="horarioPreferido">Horario disponible</label><input class="form-control" id="horarioPreferido" name="horarioPreferido" type="text" maxlength="200" value='<c:out value="${param.horarioPreferido}"/>'></div>
                            <div class="col-md-6"><label class="form-label" for="fechaPreferida">Fecha preferida</label><input class="form-control" id="fechaPreferida" name="fechaPreferida" type="date" value='<c:out value="${param.fechaPreferida}"/>'></div>
                            <div class="col-md-6"><label class="form-label" for="telefono">Teléfono celular (9 dígitos)</label><input class="form-control" id="telefono" name="telefono" type="tel" pattern="9[0-9]{8}" minlength="9" maxlength="9" inputmode="numeric" placeholder="987654321" title="Escribe un número celular válido de 9 dígitos que empiece con 9 (ej. 987654321)" value='<c:out value="${empty param.telefono ? perfil.telefono : param.telefono}"/>'></div>
                        </div>
                    </fieldset>
                </div>
            </div>

            <div class="col-12">
                <p class="small text-secondary mb-3">El aporte se registrará como <strong>PENDIENTE</strong>. En dinero el máximo es S/ 5,000; en unidades físicas el máximo es 500.</p>
                <div class="d-flex flex-wrap gap-2">
                    <button class="btn btn-primary" type="submit" id="btnSubmitDonacion">Registrar donación</button>
                    <a class="btn btn-outline-secondary" href="${ctx}/donante/donaciones">Volver</a>
                </div>
            </div>
        </form>
    </c:otherwise>
</c:choose>
<script src="${ctx}/assets/js/logistica.js?v=20261202-3" defer></script>
<%@ include file="/views/common/footer.jspf" %>
