-- ============================================
-- EVALUACIÓN FINAL TRANSVERSAL
-- ============================================

-- ============================================================================
-- CASO 1: CREACIÓN DE USUARIOS Y ROLES
-- Script para crear usuarios y asignar privilegios
-- ============================================================================

-- ============================================================================
-- SECCIÓN 1: EJECUTAR COMO USUARIO SYSTEM
-- ============================================================================
--Ejecutar SHOW USER; 
SHOW USER;  
-- ----------------------------------------------------------------------------
-- PASO 1: CREAR ROLES
-- ----------------------------------------------------------------------------
--aplicado el principio de menor privilegio usando Roles. En lugar de dar permisos directos
--agrupa privilegios y facilita la administración
--creacion los roles ROL_D y ROL_C

CREATE ROLE PRY2205_ROL_D NOT IDENTIFIED;
CREATE ROLE PRY2205_ROL_C NOT IDENTIFIED;

-- Verificar creación de roles
SELECT ROLE FROM DBA_ROLES WHERE ROLE LIKE 'PRY2205%';

-- ----------------------------------------------------------------------------
-- PASO 2: CREAR USUARIOS
-- ----------------------------------------------------------------------------

-- Contraseña:12+ caracteres, 1+ minúscula, 2+ mayúsculas, 2+ números, sin nombre usuario)
--Todos tienen tablespace USERS, temporal TEMP y cuota de 10MB. 
--Tres perfiles específicos

-- Usuario Owner (propietario de los objetos)
CREATE USER PRY2205_EFT 
IDENTIFIED BY "Bd2024#Secure12"
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
QUOTA 10M ON USERS;

-- Usuario desarrollador, construye consultas e informes
CREATE USER PRY2205_EFT_DES 
IDENTIFIED BY "Dev2024#Pass12"
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
QUOTA 10M ON USERS;

-- Usuario consultor, solo ejecuta informes de lectura
CREATE USER PRY2205_EFT_CON 
IDENTIFIED BY "Query2024#Acc12"
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
QUOTA 10M ON USERS;

--Verificacion de usuarios:
SELECT 
    username, 
    account_status, 
    default_tablespace, 
    created 
FROM dba_users 
WHERE username IN ('PRY2205_EFT', 'PRY2205_EFT_DES', 'PRY2205_EFT_CON')
ORDER BY username;



-- ----------------------------------------------------------------------------
-- PASO 3: ASIGNAR PRIVILEGIOS DE SISTEMA A PRY2205_EFT (OWNER)
-- ----------------------------------------------------------------------------
--CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATESYNONYM
-- Privilegios necesarios para crear y gestionar objetos
GRANT CREATE SESSION TO PRY2205_EFT;
GRANT CREATE TABLE TO PRY2205_EFT;
GRANT CREATE VIEW TO PRY2205_EFT;
GRANT CREATE SEQUENCE TO PRY2205_EFT;
GRANT CREATE SYNONYM TO PRY2205_EFT;
GRANT CREATE PUBLIC SYNONYM TO PRY2205_EFT;
GRANT DROP PUBLIC SYNONYM TO PRY2205_EFT;
GRANT CREATE PROCEDURE TO PRY2205_EFT;

--Mostrar Privilegios 
SELECT 
    grantee, 
    privilege, 
    admin_option 
FROM 
    dba_sys_privs 
WHERE 
    grantee = 'PRY2205_EFT'
ORDER BY 
    privilege;
-- ----------------------------------------------------------------------------
-- PASO 4: ASIGNAR PRIVILEGIOS A ROLES
-- ----------------------------------------------------------------------------

-- Privilegios para ROL_D (Desarrollador)
-- Puede conectarse, crear vistas, crear perfiles y crear usuarios
GRANT CREATE SESSION TO PRY2205_ROL_D;
GRANT CREATE VIEW TO PRY2205_ROL_D;  

-- Privilegios para ROL_C (Consultor)
-- Solo puede conectarse (lectura)
GRANT CREATE SESSION TO PRY2205_ROL_C;


-- ----------------------------------------------------------------------------
-- PASO 5: ASIGNAR ROLES A USUARIOS
-- ----------------------------------------------------------------------------
-- Asignar rol al desarrollador
--para el Desarrollador, con permisos de creación de vistas y usuarios.
GRANT PRY2205_ROL_D TO PRY2205_EFT_DES;
ALTER USER PRY2205_EFT_DES DEFAULT ROLE PRY2205_ROL_D;

-- Asignar rol al consultor
--permisos estrictamente de lectura 
GRANT PRY2205_ROL_C TO PRY2205_EFT_CON;
ALTER USER PRY2205_EFT_CON DEFAULT ROLE PRY2205_ROL_C;



--Mostrar roles
SELECT 
    role, 
    privilege, 
    admin_option 
FROM 
    role_sys_privs 
WHERE 
    role IN ('PRY2205_ROL_D', 'PRY2205_ROL_C')
ORDER BY 
    role;
-- ============================================================================
-- SECCIÓN 2: EJECUTAR COMO PRY2205_EFT (OWNER)
-- Conectarse como PRY2205_EFT (owner)
-- ============================================================================
-- Ejecutar PRY2205_EFT (owner)
SHOW USER;
-- ----------------------------------------------------------------------------
-- PASO 6: POBLAR BASE DE DATOS
-- ----------------------------------------------------------------------------

-- NOTA: Aquí se ejecuta el script de población:
-- PRY2205_EFT_S9_CreaEsquemaPoblado (forma C).sql


-- ----------------------------------------------------------------------------
-- PASO 7: CREAR SINÓNIMOS PÚBLICOS
-- ----------------------------------------------------------------------------
--Esto permite que los usuarios DES y CON consulten las tablas (como PROFESIONAL o EMPRESA) 
--sin necesidad de anteponer el esquema del dueño, ocultando la estructura real de la base de datos
-- Sinónimos públicos para facilitar el acceso sin especificar el esquema

CREATE PUBLIC SYNONYM AFP FOR PRY2205_EFT.AFP;
CREATE PUBLIC SYNONYM ASESORIA FOR PRY2205_EFT.ASESORIA;
CREATE PUBLIC SYNONYM CARTOLA_PROFESIONALES FOR PRY2205_EFT.CARTOLA_PROFESIONALES;
CREATE PUBLIC SYNONYM COMUNA FOR PRY2205_EFT.COMUNA;
CREATE PUBLIC SYNONYM EMPRESA FOR PRY2205_EFT.EMPRESA;
CREATE PUBLIC SYNONYM ISAPRE FOR PRY2205_EFT.ISAPRE;
CREATE PUBLIC SYNONYM PROFESION FOR PRY2205_EFT.PROFESION;
CREATE PUBLIC SYNONYM PROFESIONAL FOR PRY2205_EFT.PROFESIONAL;
CREATE PUBLIC SYNONYM SECTOR FOR PRY2205_EFT.SECTOR;
CREATE PUBLIC SYNONYM RANGOS_SUELDOS FOR PRY2205_EFT.RANGOS_SUELDOS;
CREATE PUBLIC SYNONYM TIPO_CONTRATO FOR PRY2205_EFT.TIPO_CONTRATO;

COMMIT;

--mostrar sinonimos
SELECT 
    owner, 
    synonym_name, 
    table_owner, 
    table_name 
FROM 
    all_synonyms 
WHERE 
    owner = 'PUBLIC' 
    AND table_owner = 'PRY2205_EFT'
ORDER BY 
    synonym_name;
    

    
-- ----------------------------------------------------------------------------
-- PASO 8: OTORGAR PRIVILEGIOS SOBRE OBJETOS AL ROL DESARROLLADOR
-- ----------------------------------------------------------------------------

-- Privilegios de lectura básicos vía ROL_D
--asignación de privilegios de lectura sobre objetos específicos a un rol determinado.
GRANT SELECT ON PROFESIONAL TO PRY2205_ROL_D;
GRANT SELECT ON PROFESION TO PRY2205_ROL_D;
GRANT SELECT ON ISAPRE TO PRY2205_ROL_D;
GRANT SELECT ON AFP TO PRY2205_ROL_D;              
GRANT SELECT ON TIPO_CONTRATO TO PRY2205_ROL_D;
GRANT SELECT ON RANGOS_SUELDOS TO PRY2205_ROL_D;
GRANT SELECT ON EMPRESA TO PRY2205_ROL_D;
GRANT SELECT ON ASESORIA TO PRY2205_ROL_D;
GRANT SELECT ON COMUNA TO PRY2205_ROL_D;
GRANT SELECT ON SECTOR TO PRY2205_ROL_D;

-- Privilegios DML sobre CARTOLA_PROFESIONALES vía ROL_D
GRANT SELECT, INSERT, UPDATE, DELETE ON CARTOLA_PROFESIONALES TO PRY2205_ROL_D;

--Privilegios directos al usuario desarrollador 
GRANT SELECT, INSERT, UPDATE, DELETE ON CARTOLA_PROFESIONALES TO PRY2205_EFT_DES WITH GRANT OPTION;

COMMIT;


-- ----------------------------------------------------------------------------
-- PASO 9: OTORGAR PRIVILEGIOS SOBRE OBJETOS AL ROL CONSULTOR
-- ----------------------------------------------------------------------------

-- Solo lectura de tablas específicas necesarias para informes
-- Aplicando principio de menor privilegio
GRANT SELECT ON PROFESIONAL TO PRY2205_ROL_C;
GRANT SELECT ON ISAPRE TO PRY2205_ROL_C;
GRANT SELECT ON PROFESION TO PRY2205_ROL_C;
GRANT SELECT ON TIPO_CONTRATO TO PRY2205_ROL_C;
GRANT SELECT ON RANGOS_SUELDOS TO PRY2205_ROL_C;
GRANT SELECT ON EMPRESA TO PRY2205_ROL_C;
GRANT SELECT ON ASESORIA TO PRY2205_ROL_C;
GRANT SELECT ON COMUNA TO PRY2205_ROL_C;
GRANT SELECT ON SECTOR TO PRY2205_ROL_C;

-- Ejecutar como PRY2205_EFT (Owner)
GRANT SELECT ON VW_EMPRESAS_ASESORADAS TO PRY2205_ROL_C;

COMMIT;

-- ----------------------------------------------------------------------------
-- FIN DEL CASO 1
-- ----------------------------------------------------------------------------

-- ============================================================================
-- CASO 2: CREACIÓN DE INFORME DE REMUNERACIONES
-- ============================================================================
-- SECCIÓN: EJECUTAR COMO PRY2205_EFT_DES (Desarrollador)
-- ============================================================================
-- Conectarse como: PRY2205_EFT_DES
SHOW USER;

-- 1. Limpiar tabla por si tiene datos previos de pruebas
DELETE FROM CARTOLA_PROFESIONALES;
COMMIT;

-- 2. Insertar datos con lógica de negocio
--INITCAP para el formato de nombres
--NVL para manejar comisiones nulas
--CASE para calcular los bonos de movilización según el contrato
--Subconsultas % Honorario, calculo total a pagar
--ROUND para redondear enteros
INSERT INTO CARTOLA_PROFESIONALES (
    RUT_PROFESIONAL,
    NOMBRE_PROFESIONAL,
    PROFESION,
    ISAPRE,
    SUELDO_BASE,
    PORC_COMISION_PROFESIONAL,
    VALOR_TOTAL_COMISION,
    PORCENTAJE_HONORARIO,
    BONO_MOVILIZACION,
    TOTAL_PAGAR
)
SELECT 
    -- Rut del profesional
    P.RUTPROF AS RUT_PROFESIONAL,
    -- Nombre completo 
    INITCAP(P.NOMPRO || ' ' || P.APPPRO || ' ' || P.APMPRO) AS NOMBRE_PROFESIONAL,
    -- Nombre de la profesión 
    PR.NOMPROFESION AS PROFESION,
    -- Nombre de la Isapre
    I.NOMISAPRE AS ISAPRE,
    -- Sueldo Base
    P.SUELDO AS SUELDO_BASE,
    -- Porcentaje comisión
    NVL(P.COMISION, 0) AS PORC_COMISION_PROFESIONAL,
    -- Cálculo Valor Comisión: (Sueldo * Comision)
    ROUND(P.SUELDO * NVL(P.COMISION, 0), 0) AS VALOR_TOTAL_COMISION,
    -- Porcentaje Honorario
    (SELECT ROUND(P.SUELDO * (R.HONOR_PCT / 100), 0)
     FROM RANGOS_SUELDOS R
     WHERE P.SUELDO BETWEEN R.S_MIN AND R.S_MAX) AS PORCENTAJE_HONORARIO,     
    -- Cálculo Bono Movilización 
    CASE TC.NOMTCONTRATO
        WHEN 'Indefinido Jornada Completa' THEN 150000
        WHEN 'Indefinido Jornada Parcial'  THEN 120000
        WHEN 'Plazo fijo'                  THEN 60000  
        WHEN 'Honorarios'                  THEN 50000
        ELSE 0 
    END AS BONO_MOVILIZACION,      
    -- Cálculo del Total a Pagar 
    (P.SUELDO + 
     ROUND(P.SUELDO * NVL(P.COMISION, 0), 0) + 
     (SELECT ROUND(P.SUELDO * (R.HONOR_PCT / 100), 0)
      FROM RANGOS_SUELDOS R
      WHERE P.SUELDO BETWEEN R.S_MIN AND R.S_MAX) + 
     CASE TC.NOMTCONTRATO
         WHEN 'Indefinido Jornada Completa' THEN 150000
         WHEN 'Indefinido Jornada Parcial'  THEN 120000
         WHEN 'Plazo fijo'                  THEN 60000
         WHEN 'Honorarios'                  THEN 50000
         ELSE 0
     END) AS TOTAL_PAGAR
FROM 
    PROFESIONAL P
    INNER JOIN PROFESION PR ON P.IDPROFESION = PR.IDPROFESION 
    INNER JOIN ISAPRE I ON P.IDISAPRE = I.IDISAPRE             
    INNER JOIN TIPO_CONTRATO TC ON P.IDTCONTRATO = TC.IDTCONTRATO
ORDER BY 
    PR.NOMPROFESION ASC,
    P.SUELDO DESC,
    P.COMISION ASC,
    P.RUTPROF ASC;

-- 3. Confirmar cambios
COMMIT;

-- ============================================================================
-- REQUERIMIENTO DE SEGURIDAD
-- Ejecutar como: PRY2205_EFT_DES
-- ============================================================================
-- Conectarse con PRY2205_EFT_DES
SHOW USER;

-- Dar permiso al usuario Consultor para ver el informe
GRANT SELECT ON CARTOLA_PROFESIONALES TO PRY2205_EFT_CON;

-- Verificación visual EFT_DES
SELECT * FROM CARTOLA_PROFESIONALES;

-- ----------------------------------------------------------------------------
--Ejecutar como:PRY2205_EFT_CON
SHOW USER;
-- Verificación visual EFT_CON
SELECT * FROM CARTOLA_PROFESIONALES;

-- ----------------------------------------------------------------------------
-- ----------------------------------------------------------------------------
-- FIN DEL CASO 2
-- ----------------------------------------------------------------------------
-- ============================================================================
-- CASO 3.1: CREACIÓN DE VISTA VW_EMPRESAS_ASESORADAS
-- Ejecutar como: PRY2205_EFT
-- ============================================================================

-- Conectarse como el usuario propietario (PRY2205_EFT)
SHOW USER;

-- Crear la vista VW_EMPRESAS_ASESORADAS
--calcula años de existencia e IVA devuelto de forma dinámica
--SIN fechas fijas, sino SYSDATE - 1
CREATE OR REPLACE VIEW VW_EMPRESAS_ASESORADAS AS
SELECT 
    -- RUT_EMPRESA (formato: RUT-DV)
    E.RUT_EMPRESA || '-' || E.DV_EMPRESA AS RUT_EMPRESA,
    
    -- NOMBRE_EMPRESA 
    UPPER(E.NOMEMPRESA) AS NOMBRE_EMPRESA,
    
    -- IVA (IVA declarado)
    E.IVA_DECLARADO AS IVA,
    
    -- ANIOS_EXISTENCIA (años desde fecha de inicio de actividades)
    TRUNC(MONTHS_BETWEEN(SYSDATE, E.FECHA_INICIACION_ACTIVIDADES) / 12) AS ANIOS_EXISTENCIA,
    
    -- TOTAL_ASESORIAS_ANUALES (promedio mensual: total / 12)
    ROUND(COUNT(A.RUTPROF) / 12, 0) AS TOTAL_ASESORIAS_ANUALES,
    
    -- DEVOLUCION_IVA (IVA declarado * promedio asesorías / 100)
    ROUND((E.IVA_DECLARADO * (COUNT(A.RUTPROF) / 12)) / 100, 0) AS DEVOLUCION_IVA,
    
    -- TIPO_CLIENTE (según promedio de asesorías)
    CASE 
        WHEN ROUND(COUNT(A.RUTPROF) / 12, 2) > 5 THEN 'CLIENTE PREMIUM'
        WHEN ROUND(COUNT(A.RUTPROF) / 12, 2) BETWEEN 3 AND 5 THEN 'CLIENTE'
        ELSE 'CLIENTE POCO CONCURRIDO'
    END AS TIPO_CLIENTE,
    
    -- CORRESPONDE (promociones según tipo de cliente y cantidad de asesorías)
    CASE 
        -- CLIENTE PREMIUM (promedio > 5)
        WHEN ROUND(COUNT(A.RUTPROF) / 12, 2) > 5 THEN
            CASE 
                WHEN COUNT(A.RUTPROF) >= 7 THEN '1 ASESORIA GRATIS'
                ELSE '1 ASESORIA 40% DE DESCUENTO'
            END
        -- CLIENTE (promedio entre 3 y 5)
        WHEN ROUND(COUNT(A.RUTPROF) / 12, 2) BETWEEN 3 AND 5 THEN
            CASE 
                WHEN COUNT(A.RUTPROF) = 5 THEN '1 ASESORIA 30% DE DESCUENTO'
                ELSE '1 ASESORIA 20% DE DESCUENTO'
            END
        -- CLIENTE POCO CONCURRIDO (promedio < 3)
        ELSE 'CAPTAR CLIENTE'
    END AS CORRESPONDE

FROM 
    EMPRESA E
    INNER JOIN ASESORIA A ON E.IDEMPRESA = A.IDEMPRESA

WHERE 
    -- Solo asesorías finalizadas el año anterior al actual
    EXTRACT(YEAR FROM A.FIN) = EXTRACT(YEAR FROM SYSDATE) - 1

GROUP BY 
    E.RUT_EMPRESA,
    E.DV_EMPRESA,
    E.NOMEMPRESA,
    E.FECHA_INICIACION_ACTIVIDADES,
    E.IVA_DECLARADO

ORDER BY 
    UPPER(E.NOMEMPRESA) ASC;

-- Confirmar
COMMIT;

-- Usuario EFT Otorga permiso al usuario Consultor EFT_CON
GRANT SELECT ON VW_EMPRESAS_ASESORADAS TO PRY2205_EFT_CON;

--SINONIMO PUBLICO DE EMPRESA ASESORADAS
-- Asegura que el consultor acceda a la informacion de manera simplificada
-- Sin exponer el nombre del esquema propietario
CREATE PUBLIC SYNONYM VW_EMPRESAS_ASESORADAS 
FOR PRY2205_EFT.VW_EMPRESAS_ASESORADAS;

-- ============================================================================
-- VERIFICACIÓN: Consultar la vista
-- ============================================================================
--Conectado como: PRY2205_EFT

-- Ver estructura de la vista
DESC VW_EMPRESAS_ASESORADAS;


SELECT * FROM VW_EMPRESAS_ASESORADAS;

-- --------------------------------------------------------------------------
-- CONSULTAR LA VISTA COMO: PRY2205_EFT_CON
SHOW USER;
SELECT * FROM VW_EMPRESAS_ASESORADAS;

-- ============================================================================
-- CASO 3.2: OPTIMIZACIÓN Y PLANES DE EJECUCIÓN
-- Ejecutar como: PRY2205_EFT
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. ANÁLISIS DEL PLAN DE EJECUCIÓN INICIAL (Antes de índices)
-- ----------------------------------------------------------------------------
-- Verificamos cómo el motor de base de datos accede a los datos
EXPLAIN PLAN FOR
SELECT * FROM VW_EMPRESAS_ASESORADAS;

-- Visualización del Plan de Ejecución
-- Buscamos identificar "TABLE ACCESS FULL" que aumenta el costo
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- ----------------------------------------------------------------------------
-- 2. CREACIÓN DE ÍNDICES 
-- ----------------------------------------------------------------------------
-- Creamos índices en las columnas que participan en JOIN y en filtro WHERE

-- Índice en la FK de la tabla ASESORIA para acelerar el JOIN con EMPRESA
CREATE INDEX IDX_ASESORIA_IDEMPRESA 
ON ASESORIA(IDEMPRESA);

-- Índice en la columna FIN de ASESORIA para optimizar el filtro de año (WHERE)
CREATE INDEX IDX_ASESORIA_FECHA_FIN 
ON ASESORIA(FIN);

-- Índice en la tabla EMPRESA para optimizar el ORDER BY por nombre
CREATE INDEX IDX_EMPRESA_NOMBRE 
ON EMPRESA(NOMEMPRESA);

-- ----------------------------------------------------------------------------
-- 3. ACTUALIZACIÓN DE ESTADÍSTICAS 
-- ----------------------------------------------------------------------------
-- Es fundamental que el optimizador de Oracle sepa que los índices existen
EXEC DBMS_STATS.GATHER_SCHEMA_STATS(USER);

-- ----------------------------------------------------------------------------
-- 4. VERIFICACIÓN DEL PLAN DE EJECUCIÓN OPTIMIZADO 
-- ----------------------------------------------------------------------------
-- Volvemos a generar el plan para comparar la reducción del COSTO
EXPLAIN PLAN FOR 
SELECT * FROM VW_EMPRESAS_ASESORADAS;

-- Mostrar el nuevo plan
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- ----------------------------------------------------------------------------
-- 5. CONSULTA AL DICCIONARIO DE DATOS 
-- ----------------------------------------------------------------------------
-- Verificamos la existencia y estado de los índices creados

-- Formateo de columnas para una visualización legible en consola
COLUMN INDEX_NAME FORMAT A30
COLUMN TABLE_NAME FORMAT A20

-- Consulta al Diccionario de Datos (USER_INDEXES) para auditar el estado de los índices
-- Se verifica INDEX_NAME (Nombre), TABLE_NAME (Tabla origen) y STATUS (Estado actual)
SELECT INDEX_NAME, TABLE_NAME, INDEX_TYPE, STATUS
FROM USER_INDEXES
WHERE TABLE_NAME IN ('EMPRESA', 'ASESORIA')
ORDER BY TABLE_NAME;

-- Ver las columnas específicas asociadas a los índices creados
SELECT INDEX_NAME, COLUMN_NAME, COLUMN_POSITION
FROM USER_IND_COLUMNS
WHERE TABLE_NAME IN ('EMPRESA', 'ASESORIA')
ORDER BY INDEX_NAME, COLUMN_POSITION;


--Con esto concluyo la demostración de la Evaluación Final, 
--cumpliendo con los requisitos de seguridad, construcción de informes y optimización. Muchas gracias."











