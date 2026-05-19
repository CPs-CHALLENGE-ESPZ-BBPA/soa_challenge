CREATE TABLE quotes (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    vin VARCHAR(17) NOT NULL,
    service_name VARCHAR(100) NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    expiration_date DATE NOT NULL,
    status VARCHAR(20) DEFAULT 'OPEN'
);
