CREATE TABLE vehicles (
    vin VARCHAR(17) PRIMARY KEY,
    model VARCHAR(100) NOT NULL,
    vehicle_year INT NOT NULL,
    current_mileage BIGINT NOT NULL,
    make VARCHAR(50) DEFAULT 'Ford'
);

-- Dados iniciais para teste
INSERT INTO vehicles (vin, model, vehicle_year, current_mileage, make)
VALUES ('9BF1234567890ABCD', 'Ford Ranger', 2023, 15000, 'Ford');
INSERT INTO vehicles (vin, model, vehicle_year, current_mileage, make)
VALUES ('9BF0987654321EFGH', 'Ford Territory', 2024, 5000, 'Ford');
