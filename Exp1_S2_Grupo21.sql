-- EJECUCION DE SCRIPT --

--  SEMANA 2 - Daniel Caballero S Grupo 21  --

-- ..:: CASO 1 ::.. --

SELECT 
    -- Nº Factura: Se muestra tal cual
    numfactura AS "Nº Factura",
    
    -- Fecha Emisión: Formato '08 de Marzo 2025' (Día con dos dígitos, mes completo en español)
    -- Se utiliza "de" como texto literal y NLS_DATE_LANGUAGE para asegurar el idioma.
    TO_CHAR(fecha, 'DD "de" Month YYYY') AS "Fecha Emisión",
    
    -- RUT Cliente: Largo de 10 caracteres, rellenando con '0' a la izquierda si falta.
    LPAD(rutcliente, 10, '0') AS "RUT Cliente",
    
    -- Monto Neto, Monto Iva, Total Factura: Formato moneda con $ y separador de miles w'.'
    -- Se utiliza la máscara '$999G999G999' para que coincida con el formato de la Figura 2.
    TO_CHAR(neto, '$999G999G999') AS "Monto Neto",
    TO_CHAR(iva, '$999G999G999') AS "Monto Iva",
    TO_CHAR(total, '$999G999G999') AS "Total Factura",
    
    -- Categoría Monto: Escala definida por la empresa
    -- 0-50.000 (Bajo), 50.001-100.000 (Medio), >100.000 (Alto)
    CASE 
        WHEN total <= 50000 THEN 'Bajo'
        WHEN total > 50000 AND total <= 100000 THEN 'Medio'
        ELSE 'Alto'
    END AS "Categoría Monto",
    
    -- Forma de pago: Clasificación según código
    -- Efectivo, 2: Débito, 3: Crédito, Otro: Cheque
    CASE codpago
        WHEN 1 THEN 'EFECTIVO'
        WHEN 2 THEN 'TARJETA DEBITO'
        WHEN 3 THEN 'TARJETA CREDITO'
        ELSE 'CHEQUE'
    END AS "Forma de pago"
    
FROM FACTURA

-- Restricción de Datos: Facturas emitidas el año ANTERIOR al actual.
-- Si SYSDATE es 2025, mostrará facturas del 2024.
WHERE EXTRACT(YEAR FROM fecha) = EXTRACT(YEAR FROM SYSDATE) - 1

-- Ordenamiento: Fecha descendente y Monto Neto descendente.
ORDER BY 
    fecha DESC, 
    neto DESC;
    
    
-- ..:: CASO 2 ::.. --

SELECT 
    -- RUT Cliente: Invertido (derecha a izquierda) y rellenado con '*' hasta largo 12
    -- lPAD rellena con asteriscos los espacios sobrantes.
    LPAD(rutcliente, 12, '*') AS "RUT",
    
    -- Nombre Cliente: Directo de la tabla
    nombre AS "Nombre Cliente",
    
    -- Fono Contacto: Manejo de nulos con mensaje 'Sin teléfono'
    NVL(TO_CHAR(telefono), 'Sin teléfono') AS "Fono Contacto",
    
    -- Comuna: Manejo de nulos con mensaje 'Sin comuna'
    NVL(TO_CHAR(codcomuna), 'Sin comuna') AS "Comuna",
    
    -- Columna de estado (A)
    estado AS "ESTADO",
    
    -- Estado de Crédito con formato: Categoría ( $Monto )
    CASE 
        WHEN (saldo / credito) < 0.5 THEN 'Bueno  ( ' || TO_CHAR(credito - saldo, '$99G999G999') || ')'
        WHEN (saldo / credito) BETWEEN 0.5 AND 0.8 THEN 'Regular ( ' || TO_CHAR(saldo, '$99G999G999') || ')'
        ELSE 'Crítico'
    END AS "Estado Crédito",
    
    -- Dominio de correo en MAYÚSCULAS
    CASE 
        WHEN mail IS NULL THEN 'Correo no registrado'
        ELSE UPPER(SUBSTR(mail, INSTR(mail, '@') + 1))
    END AS "Dominio Correo"
    
FROM CLIENTE

-- Restricción: Clientes activos con crédito real
WHERE estado = 'A' AND credito > 0

-- Orden: Alfabético por nombre
ORDER BY nombre ASC;



-- ..:: CASO 3 ::.. --

SELECT 
    -- ID del Producto (Columna CODPRODUCTO en la imagen)
    CODPRODUCTO AS "ID",
    
    -- Descripción del Producto
    DESCRIPCION AS "Descripción de Producto",
    
    -- Valor de Compra en USD con manejo de nulos
    NVL(TO_CHAR(VALORCOMPRADOLAR) || ' USD', 'Sin registro') AS "Compra en USD",
    
    -- Conversión a CLP usando Variable de Sustitución &TIPOCAMBIO_DOLAR
    -- Se formatea con $ y separador de miles
    CASE 
        WHEN VALORCOMPRADOLAR IS NULL THEN 'Sin registro'
        ELSE TO_CHAR(VALORCOMPRADOLAR * &TIPOCAMBIO_DOLAR, '$999G999G999') || ' PESOS'
    END AS "USD convertido",
    
    -- Stock Actual (Columna TOTALSTOCK en la imagen)
    TOTALSTOCK AS "Stock",
    
    -- Alertas de Stock basadas en variables de umbral
    CASE 
        WHEN TOTALSTOCK IS NULL THEN 'Sin datos'
        WHEN TOTALSTOCK < &UMBRAL_BAJO THEN '¡ALERTA stock muy bajo!'
        WHEN TOTALSTOCK BETWEEN &UMBRAL_BAJO AND &UMBRAL_ALTO THEN '¡Reabastecer pronto!'
        ELSE 'OK'
    END AS "Alerta Stock",
    
    -- Precio Oferta (10% de descuento si TOTALSTOCK > 80)
    -- Calculado sobre VUNITARIO
    CASE 
        WHEN TOTALSTOCK > 80 THEN TO_CHAR(VUNITARIO * 0.9, '$999G999G999')
        ELSE 'N/A'
    END AS "Precio Oferta"

FROM producto

WHERE 
    -- Restricción: Descripción contiene 'ZAPATO' y Procedencia es 'I'
    -- Se usa UPPER para asegurar coincidencia con los datos en mayúsculas de la imagen
    UPPER(DESCRIPCION) LIKE '%ZAPATO%'
    AND PROCEDENCIA = 'I'

ORDER BY 
    -- Ordenamiento descendente por ID
    CODPRODUCTO DESC;
