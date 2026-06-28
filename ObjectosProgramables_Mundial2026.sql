--Objectos programables

-- Consultar tabla de posiciones de un grupo

CREATE PROCEDURE sp_PosicionesGrupo
(
    @idGrupo INT
)
AS
BEGIN
    SELECT s.nombreSeleccion,
           p.puntosTabla,
           p.golesFavorTabla,
           p.golesContraTabla
    FROM Posiciones p
    INNER JOIN Seleccion s
    ON p.idSeleccion = s.idSeleccion
    WHERE p.idGrupo = @idGrupo
    ORDER BY p.puntosTabla DESC;
END
GO
--Diferencia de goles

CREATE FUNCTION fn_DiferenciaGoles
(
    @favor INT,
    @contra INT
)
RETURNS INT
AS
BEGIN
    RETURN @favor - @contra
END
GO

--Cantidad de jugadores por selección
CREATE FUNCTION fn_CantidadJugadores
(
    @idSeleccion INT
)
RETURNS INT
AS
BEGIN
    DECLARE @cantidad INT

    SELECT @cantidad = COUNT(*)
    FROM Jugador
    WHERE idSeleccion = @idSeleccion

    RETURN @cantidad
END
GO

--Actualizar posiciones automáticamente al registrar un resultado
CREATE TRIGGER tr_ActualizarPosiciones
ON Juegan
AFTER INSERT
AS
BEGIN
    PRINT 'Actualizar tabla de posiciones'
END
GO

--Evitar más de dos selecciones por partido
CREATE TRIGGER tr_ValidarPartido
ON Juegan
AFTER INSERT
AS
BEGIN
    IF EXISTS(
        SELECT idPartido
        FROM Juegan
        GROUP BY idPartido
        HAVING COUNT(*) > 2
    )
    BEGIN
        ROLLBACK TRANSACTION
        PRINT 'Un partido solo puede tener dos selecciones'
    END
END
GO

--Validar asistencia del estadio

CREATE TRIGGER tr_ControlCapacidad
ON Partido
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS(
        SELECT *
        FROM inserted i
        INNER JOIN Estadio e
        ON i.idEstadio = e.idEstadio
        WHERE i.asistenciasPartido > e.capacidadEstadio
    )
    BEGIN
        ROLLBACK TRANSACTION
        PRINT 'Se excede la capacidad del estadio'
    END
END
GO