CREATE DATABASE IF NOT EXISTS blinkit_db;
USE blinkit_db;

CREATE TABLE blinkit_sales (
    item_fat_content VARCHAR(20),
    item_identifier VARCHAR(20),
    item_type VARCHAR(50),
    outlet_establishment_year INT,
    outlet_identifier VARCHAR(20),
    outlet_location_type VARCHAR(20),
    outlet_size VARCHAR(20),
    outlet_type VARCHAR(50),
    item_visibility DECIMAL(10,6),
    item_weight DECIMAL(10,2) NULL,
    sales DECIMAL(10,2),
    rating DECIMAL(3,1)
);

LOAD DATA LOCAL INFILE ' '-- file location here
INTO TABLE blinkit_sales
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    item_fat_content,
    item_identifier,
    item_type,
    outlet_establishment_year,
    outlet_identifier,
    outlet_location_type,
    outlet_size,
    outlet_type,
    item_visibility,
    @v_weight,
    sales,
    rating
)
SET item_weight = NULLIF(@v_weight, '');
