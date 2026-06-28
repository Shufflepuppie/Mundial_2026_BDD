-- VIEWS – Base de datos Mundial 2026

USE Mundial
GO

-- 1. vw_TablaGrupos
--    Tabla de posiciones completa por grupo.
--    Incluye diferencia de goles calculada dinámicamente.

CREATE OR ALTER VIEW vw_TablaGrupos AS
SELECT
    g.nombreGrupo AS Grupo,
    s.nombreSeleccion AS Seleccion,
    p.jugadosTabla AS PartidosJugados,
    p.ganadosTabla AS Ganados,
    p.empatadosTabla AS Empatados,
    p.perdidosTabla AS Perdidos,
    p.golesFavorTabla AS GolesFavor,
    p.golesContraTabla AS GolesContra,
    (p.golesFavorTabla - p.golesContraTabla) AS DatosGoles,
    p.puntosTabla AS Puntos
FROM Posiciones p
JOIN Seleccion s ON s.idSeleccion = p.idSeleccion
JOIN Grupo g ON g.idGrupo = p.idGrupo
GO

-- 2. vw_ResultadosPartidos
--    Muestra resultados legibles: "Argentina 3 - 1 Jordania"
--    con grupo, fecha y estadio.
CREATE OR ALTER VIEW vw_ResultadosPartidos AS
SELECT
    f.nombreFase AS Fase,
    g.nombreGrupo AS Grupo,
    pa.fechaPartido AS Fecha,
    sl.nombreSeleccion AS Local,
    jl.golesJuegan AS GolesLocal,
    jv.golesJuegan AS GolesVisitante,
    sv.nombreSeleccion AS Visitante,
    CONCAT(sl.nombreSeleccion, ' ',jl.golesJuegan, ' - ',jv.golesJuegan, ' ', sv.nombreSeleccion) AS Marcador,
    e.nombreEstadio AS Estadio,
    c.nombreCiudad AS Ciudad,
    pa.duracionPartido AS Duracion,
    pa.asistenciasPartido AS Asistencia,
    pa.tarjetasAmarillasPartido AS TarjetasAmarillas,
    pa.tarjetasRojasPartido AS TarjetasRojas
FROM Partido pa
JOIN Juegan jl ON jl.idPartido = pa.idPartido AND jl.esLocal = 1
JOIN Seleccion sl ON sl.idSeleccion = jl.idSeleccion
JOIN Juegan jv ON jv.idPartido = pa.idPartido AND jv.esLocal = 0
JOIN Seleccion sv ON sv.idSeleccion = jv.idSeleccion
JOIN Estadio e ON e.idEstadio = pa.idEstadio
JOIN Ciudad c ON c.idCiudad = e.idCiudad
JOIN Fase f ON f.idFase = pa.idFase
LEFT JOIN Grupo g ON g.idGrupo = sl.idGrupo
GO

-- 3. vw_GoleadoresEquipos
--    Ranking ofensivo: goles acumulados por selección
--    en todos los partidos jugados.
CREATE OR ALTER VIEW vw_GoleadoresEquipos AS
SELECT
    g.nombreGrupo AS Grupo,
    s.nombreSeleccion AS Seleccion,
    COUNT(DISTINCT j.idPartido) AS PartidosJugados,
    SUM(j.golesJuegan) AS TotalGoles,
    SUM(j.tarjetasAmarillasSel) AS TotalAmarillas,
    SUM(j.tarjetasRojasSel) AS TotalRojas,
    CAST(
        CASE WHEN COUNT(DISTINCT j.idPartido) = 0 THEN 0
             ELSE SUM(j.golesJuegan) * 1.0 / COUNT(DISTINCT j.idPartido)
        END AS DECIMAL(4,2)
    )                                                   AS PromedioGolesPorPartido
FROM Juegan    j
JOIN Seleccion s ON s.idSeleccion = j.idSeleccion
LEFT JOIN Grupo g ON g.idGrupo = s.idGrupo
GROUP BY
    g.nombreGrupo,
    s.nombreSeleccion
GO

-- 4. vw_Fixture
--    Fixture completo: fecha, hora, ronda, equipos,
--    estadio y ciudad. Une Calendario con toda la info.
CREATE OR ALTER VIEW vw_Fixture AS
SELECT
    cal.idCalendario AS NumPartido,
    cal.ronda AS Ronda,
    cal.fechaProgramada AS Fecha,
    cal.horaProgramada AS Hora,
    f.nombreFase AS Fase,
    sl.nombreSeleccion AS Local,
    sv.nombreSeleccion AS Visitante,
    CASE
        WHEN jl.golesJuegan IS NOT NULL
        THEN CONCAT(jl.golesJuegan, ' - ', jv.golesJuegan)
        ELSE 'Por jugar'
    END AS Resultado,
    e.nombreEstadio AS Estadio,
    c.nombreCiudad AS Ciudad,
    pa.nombrePais AS Pais
FROM Calendario  cal
JOIN Partido par ON par.idPartido  = cal.idPartido
JOIN Fase f ON f.idFase = par.idFase
JOIN Estadio e ON e.idEstadio = cal.idEstadio
JOIN Ciudad c ON c.idCiudad = e.idCiudad
JOIN Pais pa ON pa.idPais = c.idPais
LEFT JOIN Juegan jl ON jl.idPartido  = par.idPartido AND jl.esLocal = 1
LEFT JOIN Seleccion sl ON sl.idSeleccion = jl.idSeleccion
LEFT JOIN Juegan jv ON jv.idPartido  = par.idPartido AND jv.esLocal = 0
LEFT JOIN Seleccion sv ON sv.idSeleccion = jv.idSeleccion
GO

-- 5. vw_PartidosPorFase
--    Todos los partidos agrupados por fase del torneo.
--    Ideal para mostrar el bracket eliminatorio.
CREATE OR ALTER VIEW vw_PartidosPorFase AS
SELECT
    f.ordenFase AS OrdenFase,
    f.nombreFase AS Fase,
    par.idPartido AS IdPartido,
    par.fechaPartido AS Fecha,
    sl.nombreSeleccion AS Local,
    jl.golesJuegan AS GolesLocal,
    jv.golesJuegan AS GolesVisitante,
    sv.nombreSeleccion AS Visitante,
    CASE
        WHEN jl.golesJuegan IS NOT NULL AND jv.golesJuegan IS NOT NULL
        THEN CONCAT(sl.nombreSeleccion, ' ',
                    jl.golesJuegan, ' - ',
                    jv.golesJuegan, ' ',
                    sv.nombreSeleccion)
        ELSE CONCAT(sl.nombreSeleccion, ' vs ', sv.nombreSeleccion)
    END AS Marcador,
    CASE
        WHEN jl.golesJuegan > jv.golesJuegan  THEN sl.nombreSeleccion
        WHEN jv.golesJuegan > jl.golesJuegan  THEN sv.nombreSeleccion
        WHEN jl.golesJuegan = jv.golesJuegan
             AND jl.golesJuegan IS NOT NULL    THEN 'Empate / Penales'
        ELSE NULL
    END AS Ganador,
    e.nombreEstadio AS Estadio,
    c.nombreCiudad AS Ciudad,
    par.asistenciasPartido AS Asistencia
FROM Partido par
JOIN Fase f ON f.idFase = par.idFase
JOIN Estadio e ON e.idEstadio = par.idEstadio
JOIN Ciudad c ON c.idCiudad = e.idCiudad
LEFT JOIN Juegan jl ON jl.idPartido = par.idPartido AND jl.esLocal = 1
LEFT JOIN Seleccion sl ON sl.idSeleccion = jl.idSeleccion
LEFT JOIN Juegan jv ON jv.idPartido = par.idPartido AND jv.esLocal = 0
LEFT JOIN Seleccion sv ON sv.idSeleccion = jv.idSeleccion
GO

-- 6. vw_ArbitrosPorPartido
--    Qué árbitros dirigieron cada partido y en qué rol.
--    Une Dirige / Árbitro / Persona / Partido / Estadio.
CREATE OR ALTER VIEW vw_ArbitrosPorPartido AS
SELECT
    par.idPartido AS IdPartido,
    par.fechaPartido AS Fecha,
    f.nombreFase AS Fase,
    sl.nombreSeleccion AS Local,
    sv.nombreSeleccion AS Visitante,
    -- Árbitro
    CONCAT(
        ISNULL(pe.nombre1, ''), ' ',
        ISNULL(pe.nombre2, ''), ' ',
        pe.apellido1, ' ',
        ISNULL(pe.apellido2, '')
    ) AS NombreArbitro,
    pe.paisOrigen AS PaisArbitro,
    ar.funcionArbitro AS FuncionGeneral,
    di.rolEnPartido AS RolEnEstePartido,
    ar.añoInicioArbitro AS AñoInicio,
    e.nombreEstadio AS Estadio,
    c.nombreCiudad AS Ciudad
FROM Dirige di
JOIN Arbitro ar ON ar.idArbitro = di.idArbitro
JOIN Persona pe ON pe.idPersona = ar.idPersona
JOIN Partido par ON par.idPartido = di.idPartido
JOIN Fase f ON f.idFase = par.idFase
JOIN Estadio e ON e.idEstadio = par.idEstadio
JOIN Ciudad c ON c.idCiudad = e.idCiudad
LEFT JOIN Juegan jl ON jl.idPartido = par.idPartido AND jl.esLocal = 1
LEFT JOIN Seleccion sl ON sl.idSeleccion = jl.idSeleccion
LEFT JOIN Juegan jv ON jv.idPartido = par.idPartido AND jv.esLocal = 0
LEFT JOIN Seleccion sv ON sv.idSeleccion = jv.idSeleccion
GO

-- CONSULTAS DE PRUEBA 

-- Tabla de posiciones Grupo E y J:
-- SELECT * FROM vw_TablaGrupos
-- WHERE Grupo IN ('Grupo E', 'Grupo J')
-- ORDER BY Grupo, Pts DESC, DG DESC, GF DESC;

-- Todos los resultados jugados:
-- SELECT * FROM vw_ResultadosPartidos
-- ORDER BY Fecha;

-- Ranking goleador de equipos:
-- SELECT * FROM vw_GoleadoresEquipos
-- ORDER BY TotalGoles DESC;

-- Fixture completo:
-- SELECT * FROM vw_Fixture
-- ORDER BY Fecha, Hora;

-- Partidos de la Fase de Grupos:
-- SELECT * FROM vw_PartidosPorFase
-- WHERE Fase = 'Fase de Grupos'
-- ORDER BY Fecha;

-- Árbitros del partido Argentina vs Jordania (idPartido = 7):
-- SELECT * FROM vw_ArbitrosPorPartido
-- WHERE IdPartido = 7;