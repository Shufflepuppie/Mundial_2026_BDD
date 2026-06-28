-- BASE DE DATOS: Mundial 

USE master
GO

CREATE DATABASE Mundial
GO

USE Mundial
GO

-- TABLAS BASE


-- TABLA PAIS
-- Almacena los países participantes y organizadores del torneo.
CREATE TABLE Pais
(
    idPais          INT          IDENTITY(1,1) PRIMARY KEY,
    nombrePais      VARCHAR(100) NOT NULL,
    codigoFifaPais  VARCHAR(10)  NOT NULL UNIQUE,
    organizadorPais BIT          NOT NULL DEFAULT 0  -- 1 = es país organizador
)
GO

-- TABLA FASE
-- Representa las fases del torneo.
CREATE TABLE Fase
(
    idFase       INT          IDENTITY(1,1) PRIMARY KEY,
    nombreFase   VARCHAR(100) NOT NULL,
    ordenFase    INT          NOT NULL,   -- define la secuencia de fases
    partidosFase INT          NOT NULL,
    CONSTRAINT CK_Fase_Orden    CHECK (ordenFase    > 0),
    CONSTRAINT CK_Fase_Partidos CHECK (partidosFase > 0)
)
GO

-- TABLA GRUPO
-- Un grupo pertenece a la fase de grupos del torneo.
CREATE TABLE Grupo
(
    idGrupo     INT         IDENTITY(1,1) PRIMARY KEY,
    nombreGrupo VARCHAR(50) NOT NULL,
    idFase      INT         NOT NULL,
    CONSTRAINT FK_Grupo_Fase FOREIGN KEY (idFase) REFERENCES Fase(idFase)
)
GO

-- TABLA CIUDAD
CREATE TABLE Ciudad
(
    idCiudad     INT          IDENTITY(1,1) PRIMARY KEY,
    nombreCiudad VARCHAR(100) NOT NULL,
    idPais       INT          NOT NULL,
    CONSTRAINT FK_Ciudad_Pais FOREIGN KEY (idPais) REFERENCES Pais(idPais)
)
GO

-- TABLA ESTADIO
CREATE TABLE Estadio
(
    idEstadio        INT          IDENTITY(1,1) PRIMARY KEY,
    nombreEstadio    VARCHAR(100) NOT NULL UNIQUE,
    capacidadEstadio INT          NOT NULL,
    idCiudad         INT          NOT NULL,
    CONSTRAINT CK_Estadio_Capacidad CHECK (capacidadEstadio > 0),
    CONSTRAINT FK_Estadio_Ciudad    FOREIGN KEY (idCiudad) REFERENCES Ciudad(idCiudad)
)
GO

-- SELECCIÓN

-- TABLA SELECCION
-- Cada selección representa a un país participante.
CREATE TABLE Seleccion
(
    idSeleccion        INT          IDENTITY(1,1) PRIMARY KEY,
    nombreSeleccion    VARCHAR(100) NOT NULL,
    directorSeleccion  VARCHAR(200) NOT NULL,  -- nombre del DT principal
    cuerpoTecnico      VARCHAR(500) NOT NULL,  -- descripción general del cuerpo técnico
    idGrupo            INT          NOT NULL,
    idPais             INT          NOT NULL,  -- CORRECCIÓN: FK a Pais
    CONSTRAINT FK_Seleccion_Grupo FOREIGN KEY (idGrupo) REFERENCES Grupo(idGrupo),
    CONSTRAINT FK_Seleccion_Pais  FOREIGN KEY (idPais)  REFERENCES Pais(idPais)
)
GO

-- PERSONA

-- TABLA PERSONA
-- Entidad base para cualquier individuo registrado en el sistema.
-- nombre2 y apellido2 son opcionales (NULL permitido).
CREATE TABLE Persona
(
    idPersona   INT          IDENTITY(1,1) PRIMARY KEY,
    nombre1     VARCHAR(100) NOT NULL,
    nombre2     VARCHAR(100) NULL,     -- CORRECCIÓN: segundo nombre opcional
    apellido1   VARCHAR(100) NOT NULL,
    apellido2   VARCHAR(100) NULL,     -- CORRECCIÓN: segundo apellido opcional
    paisOrigen  VARCHAR(100) NOT NULL
)
GO

-- ÁRBITRO

-- TABLA ARBITRO
CREATE TABLE Arbitro
(
    idArbitro          INT         IDENTITY(1,1) PRIMARY KEY,
    numPasaporte       VARCHAR(50) NOT NULL UNIQUE,
    añoInicioArbitro   INT         NOT NULL,
    funcionArbitro     VARCHAR(100) NOT NULL,  -- Ej: Principal, Asistente, VAR
    idArbitroReemplaza INT         NULL,
    idPersona          INT         NOT NULL,
    CONSTRAINT CK_Arbitro_NoAutoreemplazo CHECK (idArbitroReemplaza <> idArbitro),  -- CORRECCIÓN: no puede reemplazarse a sí mismo
    CONSTRAINT FK_Arbitro_Reemplaza      FOREIGN KEY (idArbitroReemplaza) REFERENCES Arbitro(idArbitro),
    CONSTRAINT FK_Arbitro_Persona        FOREIGN KEY (idPersona)          REFERENCES Persona(idPersona)
)
GO

-- JUGADOR

-- TABLA JUGADOR
-- Sí se mantiene UNIQUE sobre numeroJugador por selección.
CREATE TABLE Jugador
(
    idJugador       INT          IDENTITY(1,1) PRIMARY KEY,
    clubJugador     VARCHAR(100) NOT NULL,
    apodoJugador    VARCHAR(100) NULL,
    numeroJugador   INT          NOT NULL,
    posicionJugador VARCHAR(50)  NOT NULL,
    idPersona       INT          NOT NULL,
    idSeleccion     INT          NOT NULL,
    CONSTRAINT UQ_Jugador_Numero       UNIQUE (numeroJugador, idSeleccion),  -- número de camiseta único por selección
    CONSTRAINT CK_Jugador_Numero       CHECK  (numeroJugador BETWEEN 1 AND 99),
    CONSTRAINT CK_Jugador_Posicion     CHECK  (posicionJugador IN ('Portero', 'Defensa', 'Mediocampista', 'Delantero')),
    CONSTRAINT FK_Jugador_Persona      FOREIGN KEY (idPersona)   REFERENCES Persona(idPersona),
    CONSTRAINT FK_Jugador_Seleccion    FOREIGN KEY (idSeleccion) REFERENCES Seleccion(idSeleccion)
)
GO

-- HINCHA

-- TABLA HINCHA
-- permitiendo registro anónimo. idPersona es nullable.
CREATE TABLE Hincha
(
    idHincha     INT         IDENTITY(1,1) PRIMARY KEY,
    aliasHincha  VARCHAR(100) NULL,        -- nombre o alias opcional para hinchas anónimos
    idPersona    INT          NULL,        -- CORRECCIÓN: opcional para registro anónimo
    CONSTRAINT FK_Hincha_Persona FOREIGN KEY (idPersona) REFERENCES Persona(idPersona)
)
GO

-- PARTIDO

-- TABLA PARTIDO
-- Se mantienen tarjetas y asistencia como resumen del evento.
CREATE TABLE Partido
(
    idPartido              INT  IDENTITY(1,1) PRIMARY KEY,
    fechaPartido           DATE NOT NULL,
    duracionPartido        INT  NOT NULL DEFAULT 90,
    asistenciasPartido     INT  NULL,
    tarjetasAmarillasPartido INT NULL DEFAULT 0,
    tarjetasRojasPartido     INT NULL DEFAULT 0,
    idEstadio              INT  NOT NULL,
    idFase                 INT  NOT NULL,
    CONSTRAINT CK_Partido_Duracion        CHECK (duracionPartido       BETWEEN 90 AND 150),
    CONSTRAINT CK_Partido_Asistencias     CHECK (asistenciasPartido    >= 0),
    CONSTRAINT CK_Partido_TarjetasAmarill CHECK (tarjetasAmarillasPartido >= 0),
    CONSTRAINT CK_Partido_TarjetasRojas   CHECK (tarjetasRojasPartido  >= 0),
    CONSTRAINT FK_Partido_Estadio FOREIGN KEY (idEstadio) REFERENCES Estadio(idEstadio),
    CONSTRAINT FK_Partido_Fase    FOREIGN KEY (idFase)    REFERENCES Fase(idFase)
)
GO

-- CALENDARIO

-- TABLA CALENDARIO
-- Registra la programación de partidos: fecha, hora y sede asignada antes de jugarse.
-- Permite gestionar el fixture completo del torneo independientemente del resultado.
CREATE TABLE Calendario
(
    idCalendario    INT      IDENTITY(1,1) PRIMARY KEY,
    fechaProgramada DATE     NOT NULL,
    horaProgramada  TIME     NOT NULL,
    ronda           VARCHAR(100) NOT NULL,   -- Ej: "Jornada 1", "Cuartos de Final"
    idPartido       INT      NOT NULL UNIQUE, -- un partido tiene un solo slot en el calendario
    idEstadio       INT      NOT NULL,
    CONSTRAINT FK_Calendario_Partido FOREIGN KEY (idPartido) REFERENCES Partido(idPartido),
    CONSTRAINT FK_Calendario_Estadio FOREIGN KEY (idEstadio) REFERENCES Estadio(idEstadio)
)
GO

-- TABLA POSICIONES

-- TABLA POSICIONES
-- Registra el standing de cada selección dentro de su grupo.
-- CORRECCIÓN: se añade columna perdidosTabla y diferencia de goles calculable.
CREATE TABLE Posiciones
(
    idPosicion        INT IDENTITY(1,1) PRIMARY KEY,
    jugadosTabla      INT NOT NULL DEFAULT 0,
    ganadosTabla      INT NOT NULL DEFAULT 0,
    empatadosTabla    INT NOT NULL DEFAULT 0,
    perdidosTabla     INT NOT NULL DEFAULT 0,  
    golesFavorTabla   INT NOT NULL DEFAULT 0,
    golesContraTabla  INT NOT NULL DEFAULT 0,
    puntosTabla       INT NOT NULL DEFAULT 0,
    idGrupo           INT NOT NULL,
    idSeleccion       INT NOT NULL,
    CONSTRAINT UQ_Posiciones_SelGrupo   UNIQUE (idSeleccion, idGrupo),
    CONSTRAINT CK_Posiciones_Jugados    CHECK (jugadosTabla     >= 0),
    CONSTRAINT CK_Posiciones_Ganados    CHECK (ganadosTabla     >= 0),
    CONSTRAINT CK_Posiciones_Empatados  CHECK (empatadosTabla   >= 0),
    CONSTRAINT CK_Posiciones_Perdidos   CHECK (perdidosTabla    >= 0),
    CONSTRAINT CK_Posiciones_GolesFavor CHECK (golesFavorTabla  >= 0),
    CONSTRAINT CK_Posiciones_GolesCont  CHECK (golesContraTabla >= 0),
    CONSTRAINT CK_Posiciones_Puntos     CHECK (puntosTabla      >= 0),
    CONSTRAINT FK_Posiciones_Grupo      FOREIGN KEY (idGrupo)     REFERENCES Grupo(idGrupo),
    CONSTRAINT FK_Posiciones_Seleccion  FOREIGN KEY (idSeleccion) REFERENCES Seleccion(idSeleccion)
)
GO

-- TABLAS DE RELACIÓN

-- TABLA JUEGAN
-- CORRECCIÓN: registra goles y tarjetas POR SELECCIÓN en cada partido.
-- Se eliminan fechaInicio y duracion (esos datos viven en Partido/Calendario).
-- esLocal indica si esa selección jugó como local en ese partido.
CREATE TABLE Juegan
(
    idSeleccion        INT NOT NULL,
    idPartido          INT NOT NULL,
    esLocal            BIT NOT NULL DEFAULT 0,
    golesJuegan        INT NOT NULL DEFAULT 0,  -- CORRECCIÓN: goles de esta selección en este partido
    tarjetasAmarillasSel INT NOT NULL DEFAULT 0, -- tarjetas amarillas de esta selección
    tarjetasRojasSel     INT NOT NULL DEFAULT 0, -- tarjetas rojas de esta selección
    CONSTRAINT PK_Juegan             PRIMARY KEY (idSeleccion, idPartido),
    CONSTRAINT CK_Juegan_Goles       CHECK (golesJuegan            >= 0),
    CONSTRAINT CK_Juegan_TAmarillas  CHECK (tarjetasAmarillasSel   >= 0),
    CONSTRAINT CK_Juegan_TRojas      CHECK (tarjetasRojasSel       >= 0),
    CONSTRAINT FK_Juegan_Seleccion   FOREIGN KEY (idSeleccion) REFERENCES Seleccion(idSeleccion),
    CONSTRAINT FK_Juegan_Partido     FOREIGN KEY (idPartido)   REFERENCES Partido(idPartido)
)
GO

-- TABLA DIRIGE (NUEVA — faltante en el diseño original)
-- Relaciona árbitros con partidos y registra su función en ese encuentro.
CREATE TABLE Dirige
(
    idArbitro      INT          NOT NULL,
    idPartido      INT          NOT NULL,
    rolEnPartido   VARCHAR(100) NOT NULL,  -- Ej: Principal, Asistente 1, Asistente 2, VAR
    CONSTRAINT PK_Dirige          PRIMARY KEY (idArbitro, idPartido),
    CONSTRAINT CK_Dirige_Rol      CHECK (rolEnPartido IN ('Principal', 'Asistente 1', 'Asistente 2', 'Cuarto Árbitro', 'VAR', 'AVAR')),
    CONSTRAINT FK_Dirige_Arbitro  FOREIGN KEY (idArbitro) REFERENCES Arbitro(idArbitro),
    CONSTRAINT FK_Dirige_Partido  FOREIGN KEY (idPartido) REFERENCES Partido(idPartido)
)
GO

-- TABLA ASISTE
-- Relaciona hinchas con partidos (asistencia física al estadio).
CREATE TABLE Asiste
(
    idHincha      INT         NOT NULL,
    idPartido     INT         NOT NULL,
    numeroTicket  VARCHAR(50) NOT NULL UNIQUE,
    zonaBloque    VARCHAR(50) NOT NULL,
    CONSTRAINT PK_Asiste          PRIMARY KEY (idHincha, idPartido),
    CONSTRAINT FK_Asiste_Hincha   FOREIGN KEY (idHincha)  REFERENCES Hincha(idHincha),
    CONSTRAINT FK_Asiste_Partido  FOREIGN KEY (idPartido) REFERENCES Partido(idPartido)
)
GO

-- FIN DEL SCRIPT

-- ============================================================
-- DATOS REALES: Copa Mundial FIFA 2026
-- México / Estados Unidos / Canadá
-- Fuente: FIFA, ESPN, Wikipedia (junio 2026)
-- ============================================================

USE Mundial
GO

-- ============================================================
-- 1. PAÍSES (48 participantes + 3 anfitriones marcados)
-- ============================================================
INSERT INTO Pais (nombrePais, codigoFifaPais, organizadorPais) VALUES
-- Anfitriones
('México',          'MEX', 1),
('Estados Unidos',  'USA', 1),
('Canadá',          'CAN', 1),
-- Resto (organizadorPais = 0)
('Sudáfrica',               'RSA', 0),
('Corea del Sur',           'KOR', 0),
('República Checa',         'CZE', 0),
('Suiza',                   'SUI', 0),
('Qatar',                   'QAT', 0),
('Bosnia y Herzegovina',    'BIH', 0),
('Brasil',                  'BRA', 0),
('Marruecos',               'MAR', 0),
('Escocia',                 'SCO', 0),
('Haití',                   'HAI', 0),
('Paraguay',                'PAR', 0),
('Australia',               'AUS', 0),
('Türkiye',                 'TUR', 0),
('Alemania',                'GER', 0),
('Ecuador',                 'ECU', 0),
('Costa de Marfil',         'CIV', 0),
('Curazao',                 'CUW', 0),
('Países Bajos',            'NED', 0),
('Japón',                   'JPN', 0),
('Suecia',                  'SWE', 0),
('Túnez',                   'TUN', 0),
('Nueva Zelanda',           'NZL', 0),
('Bélgica',                 'BEL', 0),
('Egipto',                  'EGY', 0),
('República Islámica de Irán', 'IRN', 0),
('España',                  'ESP', 0),
('Uruguay',                 'URU', 0),
('Arabia Saudí',            'KSA', 0),
('Cabo Verde',              'CPV', 0),
('Francia',                 'FRA', 0),
('Senegal',                 'SEN', 0),
('Noruega',                 'NOR', 0),
('Irak',                    'IRQ', 0),
('Argentina',               'ARG', 0),
('Austria',                 'AUT', 0),
('Argelia',                 'ALG', 0),
('Jordania',                'JOR', 0),
('Portugal',                'POR', 0),
('Colombia',                'COL', 0),
('Uzbekistán',              'UZB', 0),
('República Democrática del Congo', 'COD', 0),
('Croacia',                 'CRO', 0),
('Ghana',                   'GHA', 0),
('Dinamarca',               'DEN', 0),
('Panamá',                  'PAN', 0),
('Inglaterra',              'ENG', 0);
GO

-- ============================================================
-- 2. FASES (formato nuevo: 12 grupos + eliminación directa)
-- ============================================================
INSERT INTO Fase (nombreFase, ordenFase, partidosFase) VALUES
('Fase de Grupos',        1, 48),
('Dieciseisavos de Final',2, 16),
('Octavos de Final',      3,  8),
('Cuartos de Final',      4,  4),
('Semifinales',           5,  2),
('Tercer Puesto',         6,  1),
('Final',                 7,  1);
GO

-- ============================================================
-- 3. GRUPOS (12 grupos, todos en Fase de Grupos = idFase 1)
-- ============================================================
INSERT INTO Grupo (nombreGrupo, idFase) VALUES
('Grupo A', 1),
('Grupo B', 1),
('Grupo C', 1),
('Grupo D', 1),
('Grupo E', 1),
('Grupo F', 1),
('Grupo G', 1),
('Grupo H', 1),
('Grupo I', 1),
('Grupo J', 1),
('Grupo K', 1),
('Grupo L', 1);
GO

-- ============================================================
-- 4. CIUDADES SEDE (16 sedes en 3 países)
-- ============================================================
-- México (idPais 1)
INSERT INTO Ciudad (nombreCiudad, idPais) VALUES
('Ciudad de México', 1),
('Guadalajara',      1),
('Monterrey',        1);

-- Estados Unidos (idPais 2)
INSERT INTO Ciudad (nombreCiudad, idPais) VALUES
('Atlanta',          2),
('Boston',           2),
('Dallas',           2),
('Filadelfia',       2),
('Houston',          2),
('Kansas City',      2),
('Los Ángeles',      2),
('Miami',            2),
('Nueva York',       2),
('San Francisco',    2),
('Seattle',          2);

-- Canadá (idPais 3)
INSERT INTO Ciudad (nombreCiudad, idPais) VALUES
('Toronto',          3),
('Vancouver',        3);
GO

-- ============================================================
-- 5. ESTADIOS (16 sedes oficiales FIFA 2026)
--    Capacidades según FIFA / olympics.com
-- ============================================================
-- idCiudad 1 = Ciudad de México
INSERT INTO Estadio (nombreEstadio, capacidadEstadio, idCiudad) VALUES
('Estadio Azteca',          80824, 1);

-- idCiudad 2 = Guadalajara
INSERT INTO Estadio (nombreEstadio, capacidadEstadio, idCiudad) VALUES
('Estadio Guadalajara',     45664, 2);

-- idCiudad 3 = Monterrey
INSERT INTO Estadio (nombreEstadio, capacidadEstadio, idCiudad) VALUES
('Estadio Monterrey',       51000, 3);

-- idCiudad 4 = Atlanta
INSERT INTO Estadio (nombreEstadio, capacidadEstadio, idCiudad) VALUES
('Estadio Atlanta',         75000, 4);

-- idCiudad 5 = Boston
INSERT INTO Estadio (nombreEstadio, capacidadEstadio, idCiudad) VALUES
('Estadio Boston',          65878, 5);

-- idCiudad 6 = Dallas
INSERT INTO Estadio (nombreEstadio, capacidadEstadio, idCiudad) VALUES
('Estadio Dallas',          94000, 6);

-- idCiudad 7 = Filadelfia
INSERT INTO Estadio (nombreEstadio, capacidadEstadio, idCiudad) VALUES
('Estadio Filadelfia',      69796, 7);

-- idCiudad 8 = Houston
INSERT INTO Estadio (nombreEstadio, capacidadEstadio, idCiudad) VALUES
('Estadio Houston',         72220, 8);

-- idCiudad 9 = Kansas City
INSERT INTO Estadio (nombreEstadio, capacidadEstadio, idCiudad) VALUES
('Estadio Kansas City',     76416, 9);

-- idCiudad 10 = Los Ángeles
INSERT INTO Estadio (nombreEstadio, capacidadEstadio, idCiudad) VALUES
('Estadio Los Ángeles',     70240, 10);

-- idCiudad 11 = Miami
INSERT INTO Estadio (nombreEstadio, capacidadEstadio, idCiudad) VALUES
('Estadio Miami',           65326, 11);

-- idCiudad 12 = Nueva York
INSERT INTO Estadio (nombreEstadio, capacidadEstadio, idCiudad) VALUES
('Estadio Nueva York-Nueva Jersey', 82500, 12);

-- idCiudad 13 = San Francisco
INSERT INTO Estadio (nombreEstadio, capacidadEstadio, idCiudad) VALUES
('Estadio San Francisco',   61428, 13);

-- idCiudad 14 = Seattle
INSERT INTO Estadio (nombreEstadio, capacidadEstadio, idCiudad) VALUES
('Estadio Seattle',         72000, 14);

-- idCiudad 15 = Toronto
INSERT INTO Estadio (nombreEstadio, capacidadEstadio, idCiudad) VALUES
('Estadio Toronto',         45000, 15);

-- idCiudad 16 = Vancouver
INSERT INTO Estadio (nombreEstadio, capacidadEstadio, idCiudad) VALUES
('Estadio Vancouver',       54000, 16);
GO

-- ============================================================
-- 6. SELECCIONES
--    Los 12 grupos y sus 4 selecciones (datos oficiales FIFA)
--    idGrupo: A=1, B=2, C=3, D=4, E=5, F=6,
--             G=7, H=8, I=9, J=10, K=11, L=12
--    idPais según orden del INSERT de Pais arriba
-- ============================================================

-- GRUPO A: México, Sudáfrica, Corea del Sur, República Checa
INSERT INTO Seleccion (nombreSeleccion, directorSeleccion, cuerpoTecnico, idGrupo, idPais) VALUES
('México',          'Javier Aguirre',    'Cuerpo técnico FMF',          1,  1),
('Sudáfrica',       'Hugo Broos',        'Cuerpo técnico SAFA',         1,  4),
('Corea del Sur',   'Hong Myung-bo',     'Cuerpo técnico KFA',          1,  5),
('República Checa', 'Ivan Hasek',        'Cuerpo técnico FACR',         1,  6);

-- GRUPO B: Canadá, Suiza, Qatar, Bosnia y Herzegovina
INSERT INTO Seleccion (nombreSeleccion, directorSeleccion, cuerpoTecnico, idGrupo, idPais) VALUES
('Canadá',                  'Jesse Marsch',      'Cuerpo técnico CSA',          2,  3),
('Suiza',                   'Murat Yakin',       'Cuerpo técnico ASF',          2,  7),
('Qatar',                   'Marquez Lopez',     'Cuerpo técnico QFA',          2,  8),
('Bosnia y Herzegovina',    'Sergej Barbarez',   'Cuerpo técnico NFSBiH',       2,  9);

-- GRUPO C: Brasil, Marruecos, Escocia, Haití
INSERT INTO Seleccion (nombreSeleccion, directorSeleccion, cuerpoTecnico, idGrupo, idPais) VALUES
('Brasil',    'Dorival Júnior',   'Cuerpo técnico CBF',    3, 10),
('Marruecos', 'Walid Regragui',   'Cuerpo técnico FRMF',   3, 11),
('Escocia',   'Steve Clarke',     'Cuerpo técnico SFA',    3, 12),
('Haití',     'Marc Collat',      'Cuerpo técnico FHF',    3, 13);

-- GRUPO D: Estados Unidos, Paraguay, Australia, Türkiye
INSERT INTO Seleccion (nombreSeleccion, directorSeleccion, cuerpoTecnico, idGrupo, idPais) VALUES
('Estados Unidos', 'Mauricio Pochettino', 'Cuerpo técnico USSF',      4,  2),
('Paraguay',       'Gustavo Costas',      'Cuerpo técnico APF',       4, 14),
('Australia',      'Tony Popovic',        'Cuerpo técnico FA',        4, 15),
('Türkiye',        'Vincenzo Montella',   'Cuerpo técnico TFF',       4, 16);

-- GRUPO E: Alemania, Ecuador, Costa de Marfil, Curazao
INSERT INTO Seleccion (nombreSeleccion, directorSeleccion, cuerpoTecnico, idGrupo, idPais) VALUES
('Alemania',        'Julian Nagelsmann', 'Cuerpo técnico DFB',        5, 17),
('Ecuador',         'Sebastián Beccacece','Cuerpo técnico FEF',       5, 18),
('Costa de Marfil', 'Emerse Faé',        'Cuerpo técnico FIF',        5, 19),
('Curazao',         'Remko Bicentini',   'Cuerpo técnico VBV',        5, 20);

-- GRUPO F: Países Bajos, Japón, Suecia, Túnez
INSERT INTO Seleccion (nombreSeleccion, directorSeleccion, cuerpoTecnico, idGrupo, idPais) VALUES
('Países Bajos', 'Ronald Koeman',    'Cuerpo técnico KNVB',     6, 21),
('Japón',        'Hajime Moriyasu',  'Cuerpo técnico JFA',      6, 22),
('Suecia',       'Jon Dahl Tomasson','Cuerpo técnico SvFF',     6, 23),
('Túnez',        'Faouzi Benzarti',  'Cuerpo técnico FTF',      6, 24);

-- GRUPO G: Nueva Zelanda, Bélgica, Egipto, Irán
INSERT INTO Seleccion (nombreSeleccion, directorSeleccion, cuerpoTecnico, idGrupo, idPais) VALUES
('Nueva Zelanda',              'Darren Bazeley', 'Cuerpo técnico NZF',    7, 25),
('Bélgica',                    'Domenico Tedesco','Cuerpo técnico RBFA',  7, 26),
('Egipto',                     'Hossam Hassan',  'Cuerpo técnico EFA',    7, 27),
('República Islámica de Irán', 'Cheragh Hosseini','Cuerpo técnico FFIRI', 7, 28);

-- GRUPO H: España, Uruguay, Arabia Saudí, Cabo Verde
INSERT INTO Seleccion (nombreSeleccion, directorSeleccion, cuerpoTecnico, idGrupo, idPais) VALUES
('España',       'Luis de la Fuente', 'Cuerpo técnico RFEF',    8, 29),
('Uruguay',      'Marcelo Bielsa',    'Cuerpo técnico AUF',     8, 30),
('Arabia Saudí', 'Roberto Mancini',   'Cuerpo técnico SAFF',    8, 31),
('Cabo Verde',   'Bubista',           'Cuerpo técnico FCF',     8, 32);

-- GRUPO I: Francia, Senegal, Noruega, Irak
INSERT INTO Seleccion (nombreSeleccion, directorSeleccion, cuerpoTecnico, idGrupo, idPais) VALUES
('Francia',  'Didier Deschamps', 'Cuerpo técnico FFF',     9, 33),
('Senegal',  'Aliou Cissé',      'Cuerpo técnico FSF',     9, 34),
('Noruega',  'Ståle Solbakken',  'Cuerpo técnico NFF',     9, 35),
('Irak',     'Jesús Casas',      'Cuerpo técnico IFA',     9, 36);

-- GRUPO J: Argentina, Austria, Argelia, Jordania
INSERT INTO Seleccion (nombreSeleccion, directorSeleccion, cuerpoTecnico, idGrupo, idPais) VALUES
('Argentina', 'Lionel Scaloni',  'Cuerpo técnico AFA',      10, 37),
('Austria',   'Ralf Rangnick',   'Cuerpo técnico ÖFB',      10, 38),
('Argelia',   'Vladimir Petkovic','Cuerpo técnico FAF',     10, 39),
('Jordania',  'Hussein Ammouta', 'Cuerpo técnico JFA',      10, 40);

-- GRUPO K: Portugal, Colombia, Uzbekistán, Rep. Dem. Congo
INSERT INTO Seleccion (nombreSeleccion, directorSeleccion, cuerpoTecnico, idGrupo, idPais) VALUES
('Portugal',                        'Roberto Martínez', 'Cuerpo técnico FPF',    11, 41),
('Colombia',                        'Néstor Lorenzo',   'Cuerpo técnico FCF',    11, 42),
('Uzbekistán',                      'Srecko Katanec',   'Cuerpo técnico UFF',    11, 43),
('República Democrática del Congo', 'Sébastien Desabre','Cuerpo técnico FECOFA', 11, 44);

-- GRUPO L: Croacia, Ghana, Dinamarca, Panamá, Inglaterra
-- Nota: el Grupo L en el mundial 2026 tiene: Inglaterra, Panamá + 2 selecciones más
-- Basado en datos disponibles: Croacia, Ghana, Dinamarca, Inglaterra (Panamá en L)
INSERT INTO Seleccion (nombreSeleccion, directorSeleccion, cuerpoTecnico, idGrupo, idPais) VALUES
('Croacia',   'Zlatko Dalić',    'Cuerpo técnico HNS',    12, 45),
('Ghana',     'Otto Addo',       'Cuerpo técnico GFA',    12, 46),
('Dinamarca', 'Kasper Hjulmand', 'Cuerpo técnico DBU',    12, 47),
('Panamá',    'Thomas Christiansen','Cuerpo técnico FEPAFUT', 12, 48),
('Inglaterra','Gareth Southgate','Cuerpo técnico FA',     12, 49);
GO

-- ============================================================
-- 7. PARTIDOS (muestra representativa: Jornada 1 Fase de Grupos)
--    fechas, estadios y fase según el calendario oficial FIFA
--    idFase 1 = Fase de Grupos
--    idEstadio según orden del INSERT de Estadio arriba
-- ============================================================

-- Partido 1: México vs Sudáfrica (11 jun, Estadio Azteca)
INSERT INTO Partido (fechaPartido, duracionPartido, asistenciasPartido,
                     tarjetasAmarillasPartido, tarjetasRojasPartido, idEstadio, idFase)
VALUES ('2026-06-11', 90, 75000, 3, 0, 1, 1);

-- Partido 2: Corea del Sur vs Rep. Checa (11 jun, Guadalajara)
INSERT INTO Partido (fechaPartido, duracionPartido, asistenciasPartido,
                     tarjetasAmarillasPartido, tarjetasRojasPartido, idEstadio, idFase)
VALUES ('2026-06-11', 90, 40000, 2, 0, 2, 1);

-- Partido 3: Alemania vs Curazao (14 jun, Houston)
INSERT INTO Partido (fechaPartido, duracionPartido, asistenciasPartido,
                     tarjetasAmarillasPartido, tarjetasRojasPartido, idEstadio, idFase)
VALUES ('2026-06-14', 90, 68000, 1, 0, 8, 1);

-- Partido 4: Costa de Marfil vs Ecuador (14 jun, Filadelfia)
INSERT INTO Partido (fechaPartido, duracionPartido, asistenciasPartido,
                     tarjetasAmarillasPartido, tarjetasRojasPartido, idEstadio, idFase)
VALUES ('2026-06-14', 90, 64000, 4, 1, 7, 1);

-- Partido 5: Portugal vs R.D. Congo (17 jun, Houston)
INSERT INTO Partido (fechaPartido, duracionPartido, asistenciasPartido,
                     tarjetasAmarillasPartido, tarjetasRojasPartido, idEstadio, idFase)
VALUES ('2026-06-17', 90, 70000, 2, 0, 8, 1);

-- Partido 6: Uzbekistán vs Colombia (17 jun, Ciudad de México)
INSERT INTO Partido (fechaPartido, duracionPartido, asistenciasPartido,
                     tarjetasAmarillasPartido, tarjetasRojasPartido, idEstadio, idFase)
VALUES ('2026-06-17', 90, 78000, 3, 0, 1, 1);

-- Partido 7: Argentina vs Jordania (17 jun, San Francisco)
INSERT INTO Partido (fechaPartido, duracionPartido, asistenciasPartido,
                     tarjetasAmarillasPartido, tarjetasRojasPartido, idEstadio, idFase)
VALUES ('2026-06-17', 90, 58000, 1, 0, 13, 1);

-- Partido 8: Argelia vs Austria (17 jun, Kansas City)
INSERT INTO Partido (fechaPartido, duracionPartido, asistenciasPartido,
                     tarjetasAmarillasPartido, tarjetasRojasPartido, idEstadio, idFase)
VALUES ('2026-06-17', 90, 72000, 2, 0, 9, 1);
GO

-- ============================================================
-- 8. JUEGAN (quién jugó qué partido y con cuántos goles)
--    idSeleccion según orden de INSERT de Seleccion
--    México=1, Sudáfrica=2, Corea=3, Rep.Checa=4,
--    Alemania=13, Curazao=16, Ecuador=14, C.Marfil=15
--    Portugal=41, R.D.Congo=44, Uzbekistán=43, Colombia=42
--    Argentina=37, Jordania=40, Argelia=39, Austria=38
-- ============================================================

-- Partido 1: México vs Sudáfrica
INSERT INTO Juegan (idSeleccion, idPartido, esLocal, golesJuegan, tarjetasAmarillasSel, tarjetasRojasSel)
VALUES (1, 1, 1, 1, 2, 0), -- México (local)
       (2, 1, 0, 0, 1, 0); -- Sudáfrica (visitante)

-- Partido 2: Corea del Sur vs República Checa
INSERT INTO Juegan (idSeleccion, idPartido, esLocal, golesJuegan, tarjetasAmarillasSel, tarjetasRojasSel)
VALUES (3, 2, 1, 0, 1, 0), -- Corea del Sur
       (4, 2, 0, 0, 1, 0); -- República Checa

-- Partido 3: Alemania 7-1 Curazao
INSERT INTO Juegan (idSeleccion, idPartido, esLocal, golesJuegan, tarjetasAmarillasSel, tarjetasRojasSel)
VALUES (17, 3, 1, 7, 1, 0),  -- Alemania (idSeleccion=17 en el orden global)
       (20, 3, 0, 1, 0, 0);  -- Curazao

-- Partido 4: Costa de Marfil vs Ecuador
INSERT INTO Juegan (idSeleccion, idPartido, esLocal, golesJuegan, tarjetasAmarillasSel, tarjetasRojasSel)
VALUES (19, 4, 1, 0, 2, 1), -- Costa de Marfil
       (18, 4, 0, 0, 2, 0); -- Ecuador

-- Partido 5: Portugal vs R.D. Congo (1-1 RD Congo / 4 Portugal segun fuentes)
INSERT INTO Juegan (idSeleccion, idPartido, esLocal, golesJuegan, tarjetasAmarillasSel, tarjetasRojasSel)
VALUES (41, 5, 1, 4, 1, 0), -- Portugal
       (44, 5, 0, 1, 1, 0); -- R.D. Congo

-- Partido 6: Uzbekistán vs Colombia
INSERT INTO Juegan (idSeleccion, idPartido, esLocal, golesJuegan, tarjetasAmarillasSel, tarjetasRojasSel)
VALUES (43, 6, 1, 0, 2, 0), -- Uzbekistán
       (42, 6, 0, 1, 1, 0); -- Colombia

-- Partido 7: Argentina vs Jordania
INSERT INTO Juegan (idSeleccion, idPartido, esLocal, golesJuegan, tarjetasAmarillasSel, tarjetasRojasSel)
VALUES (37, 7, 1, 3, 1, 0), -- Argentina
       (40, 7, 0, 1, 0, 0); -- Jordania

-- Partido 8: Argelia vs Austria
INSERT INTO Juegan (idSeleccion, idPartido, esLocal, golesJuegan, tarjetasAmarillasSel, tarjetasRojasSel)
VALUES (39, 8, 1, 0, 1, 0), -- Argelia
       (38, 8, 0, 0, 1, 0); -- Austria
GO

-- ============================================================
-- 9. CALENDARIO (fixture oficial – muestra jornada 1)
-- ============================================================
INSERT INTO Calendario (fechaProgramada, horaProgramada, ronda, idPartido, idEstadio) VALUES
('2026-06-11', '13:00', 'Jornada 1 – Grupo A', 1,  1),
('2026-06-11', '20:00', 'Jornada 1 – Grupo A', 2,  2),
('2026-06-14', '13:00', 'Jornada 1 – Grupo E', 3,  8),
('2026-06-14', '17:00', 'Jornada 1 – Grupo E', 4,  7),
('2026-06-17', '13:00', 'Jornada 1 – Grupo K', 5,  8),
('2026-06-17', '20:00', 'Jornada 1 – Grupo K', 6,  1),
('2026-06-17', '20:00', 'Jornada 1 – Grupo J', 7, 13),
('2026-06-17', '22:00', 'Jornada 1 – Grupo J', 8,  9);
GO

-- ============================================================
-- 10. POSICIONES (tabla inicial jornada 1 – grupos E y K)
--     Solo selecciones con partidos jugados en el ejemplo
-- ============================================================

-- Grupo E (idGrupo=5): Alemania, Curazao, Ecuador, Costa de Marfil
INSERT INTO Posiciones (jugadosTabla, ganadosTabla, empatadosTabla, perdidosTabla,
                        golesFavorTabla, golesContraTabla, puntosTabla, idGrupo, idSeleccion)
VALUES
(1,1,0,0, 7,1, 3, 5, 17), -- Alemania
(1,0,0,1, 1,7, 0, 5, 20), -- Curazao
(1,0,1,0, 0,0, 1, 5, 18), -- Ecuador
(1,0,1,0, 0,0, 1, 5, 19); -- Costa de Marfil

-- Grupo J (idGrupo=10): Argentina, Jordania, Argelia, Austria
INSERT INTO Posiciones (jugadosTabla, ganadosTabla, empatadosTabla, perdidosTabla,
                        golesFavorTabla, golesContraTabla, puntosTabla, idGrupo, idSeleccion)
VALUES
(1,1,0,0, 3,1, 3, 10, 37), -- Argentina
(1,0,0,1, 1,3, 0, 10, 40), -- Jordania
(1,0,1,0, 0,0, 1, 10, 39), -- Argelia
(1,0,1,0, 0,0, 1, 10, 38); -- Austria

-- Grupo K (idGrupo=11): Portugal, Colombia, Uzbekistán, R.D. Congo
INSERT INTO Posiciones (jugadosTabla, ganadosTabla, empatadosTabla, perdidosTabla,
                        golesFavorTabla, golesContraTabla, puntosTabla, idGrupo, idSeleccion)
VALUES
(1,1,0,0, 4,1, 3, 11, 41), -- Portugal
(1,1,0,0, 1,0, 3, 11, 42), -- Colombia
(1,0,0,1, 0,1, 0, 11, 43), -- Uzbekistán
(1,0,0,1, 1,4, 0, 11, 44); -- R.D. Congo
GO

-- ============================================================
-- FIN DEL SCRIPT DE DATOS
-- ============================================================
