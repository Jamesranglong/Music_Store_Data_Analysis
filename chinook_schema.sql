-- Create Database

CREATE DATABASE chinook;


-- Create the Tables

    -- REFERENCE TABLES (no dependencies)
CREATE TABLE artist (
    artist_id   SERIAL PRIMARY KEY,
    name        TEXT
);

CREATE TABLE genre (
    genre_id    SERIAL PRIMARY KEY,
    name        TEXT
);

CREATE TABLE media_type (
    media_type_id   SERIAL PRIMARY KEY,
    name            TEXT
);

CREATE TABLE playlist (
    playlist_id SERIAL PRIMARY KEY,
    name        TEXT
);

-- ALBUM (depends on artist)
CREATE TABLE album (
    album_id    SERIAL PRIMARY KEY,
    title       TEXT    NOT NULL,
    artist_id   INTEGER NOT NULL REFERENCES artist(artist_id)
);

-- EMPLOYEE (self-referencing)
CREATE TABLE employee (
    employee_id INTEGER PRIMARY KEY,
    last_name   TEXT,
    first_name  TEXT,
    title       TEXT,
    reports_to  INTEGER REFERENCES employee(employee_id),
    levels      TEXT,
    birthdate   TEXT,
    hire_date   TEXT,
    address     TEXT,
    city        TEXT,
    state       TEXT,
    country     TEXT,
    postal_code TEXT,
    phone       TEXT,
    fax         TEXT,
    email       TEXT
);

-- CUSTOMER (depends on employee)
CREATE TABLE customer (
    customer_id    INTEGER PRIMARY KEY,
    first_name     TEXT,
    last_name      TEXT,
    company        TEXT,
    address        TEXT,
    city           TEXT,
    state          TEXT,
    country        TEXT,
    postal_code    TEXT,
    phone          TEXT,
    fax            TEXT,
    email          TEXT,
    support_rep_id INTEGER REFERENCES employee(employee_id)
);

-- TRACK (depends on album, media_type, genre)
CREATE TABLE track (
    track_id      INTEGER PRIMARY KEY,
    name          TEXT           NOT NULL,
    album_id      INTEGER        REFERENCES album(album_id),
    media_type_id INTEGER        NOT NULL REFERENCES media_type(media_type_id),
    genre_id      INTEGER        REFERENCES genre(genre_id),
    composer      TEXT,
    milliseconds  INTEGER        NOT NULL,
    bytes         INTEGER,
    unit_price    NUMERIC(10,2)  NOT NULL
);

-- INVOICE (depends on customer)
CREATE TABLE invoice (
    invoice_id          INTEGER PRIMARY KEY,
    customer_id         INTEGER        NOT NULL REFERENCES customer(customer_id),
    invoice_date        TIMESTAMP      NOT NULL,
    billing_address     TEXT,
    billing_city        TEXT,
    billing_state       TEXT,
    billing_country     TEXT,
    billing_postal_code TEXT,
    total               NUMERIC(10,2)  NOT NULL
);

-- INVOICE_LINE (depends on invoice, track)
CREATE TABLE invoice_line (
    invoice_line_id INTEGER PRIMARY KEY,
    invoice_id      INTEGER        NOT NULL REFERENCES invoice(invoice_id),
    track_id        INTEGER        NOT NULL REFERENCES track(track_id),
    unit_price      NUMERIC(10,2)  NOT NULL,
    quantity        INTEGER        NOT NULL
);

-- PLAYLIST_TRACK (depends on playlist, track)
CREATE TABLE playlist_track (
    playlist_id INTEGER NOT NULL REFERENCES playlist(playlist_id),
    track_id    INTEGER NOT NULL REFERENCES track(track_id),
    PRIMARY KEY (playlist_id, track_id)
);

-- psql commands to import csv on Mac. Change the path according to the location of your csv's

\copy artist FROM '/Users/james/Desktop/Data Analytics /SQL/portfolio_project/Music_Store_Data_Analysis/Dataset/artist.csv' WITH (FORMAT csv, HEADER true);

\copy genre FROM '/Users/james/Desktop/Data Analytics /SQL/portfolio_project/Music_Store_Data_Analysis/Dataset/genre.csv' WITH (FORMAT csv, HEADER true);

\copy media_type FROM '/Users/james/Desktop/Data Analytics /SQL/portfolio_project/Music_Store_Data_Analysis/Dataset/media_type.csv' WITH (FORMAT csv, HEADER true);

\copy playlist FROM '/Users/james/Desktop/Data Analytics /SQL/portfolio_project/Music_Store_Data_Analysis/Dataset/playlist.csv' WITH (FORMAT csv, HEADER true);

\copy album FROM '/Users/james/Desktop/Data Analytics /SQL/portfolio_project/Music_Store_Data_Analysis/Dataset/album.csv' WITH (FORMAT csv, HEADER true);

\copy employee FROM '/Users/james/Desktop/Data Analytics /SQL/portfolio_project/Music_Store_Data_Analysis/Dataset/employee.csv' WITH (FORMAT csv, HEADER true);

\copy customer FROM '/Users/james/Desktop/Data Analytics /SQL/portfolio_project/Music_Store_Data_Analysis/Dataset/customer.csv' WITH (FORMAT csv, HEADER true);

\copy track FROM '/Users/james/Desktop/Data Analytics /SQL/portfolio_project/Music_Store_Data_Analysis/Dataset/track.csv' WITH (FORMAT csv, HEADER true);

\copy invoice FROM '/Users/james/Desktop/Data Analytics /SQL/portfolio_project/Music_Store_Data_Analysis/Dataset/invoice.csv' WITH (FORMAT csv, HEADER true);

\copy invoice_line FROM '/Users/james/Desktop/Data Analytics /SQL/portfolio_project/Music_Store_Data_Analysis/Dataset/invoice_line.csv' WITH (FORMAT csv, HEADER true);

\copy playlist_track FROM '/Users/james/Desktop/Data Analytics /SQL/portfolio_project/Music_Store_Data_Analysis/Dataset/playlist_track.csv' WITH (FORMAT csv, HEADER true);