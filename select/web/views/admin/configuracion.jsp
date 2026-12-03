<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %> <%@
taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Configuración" />
<%@ include file="/views/common/header.jspf" %>
<h1>Configuración de donaciones</h1>
<p>
  Los cambios se aplican al registrar nuevas donaciones. Reducir el límite no
  elimina ni cancela aportes existentes.
</p>
<c:forEach var="c" items="${configuracion}"
  ><c:if test="${c.clave == 'MAX_DONACIONES_ACTIVAS'}"
    ><c:set var="activas" value="${c.valor}" /></c:if
  ><c:if test="${c.clave == 'MAX_DONACIONES_LOTE'}"
    ><c:set var="lote" value="${c.valor}" /></c:if
></c:forEach>
<form method="post" class="panel row g-3">
  <input type="hidden" name="csrf" value="${sessionScope.csrf}" /><label
    class="col-md-6"
    >Máximo de donaciones activas por donador<input
      type="number"
      class="form-control"
      name="activas"
      min="1"
      max="100"
      required
      value="${activas}" /></label
  ><label class="col-md-6"
    >Máximo por lote (hasta 5)<input
      type="number"
      class="form-control"
      name="lote"
      min="1"
      max="5"
      required
      value="${lote}"
  /></label>
  <div><button class="btn btn-primary">Guardar configuración</button></div>
</form>
<p>
  El límite activo considera PENDIENTE, ACEPTADA y PROGRAMADA. El lote nunca
  puede superar el límite activo. La confirmación final sigue reservada al
  comedor.
</p>
<%@ include file="/views/common/footer.jspf" %>
