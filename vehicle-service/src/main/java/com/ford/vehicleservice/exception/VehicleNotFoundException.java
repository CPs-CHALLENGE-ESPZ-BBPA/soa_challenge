package com.ford.vehicleservice.exception;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.ResponseStatus;

@ResponseStatus(HttpStatus.NOT_FOUND)
public class VehicleNotFoundException extends RuntimeException {

    public VehicleNotFoundException(String vin) {
        super("Veículo com VIN '" + vin + "' não foi localizado na base de dados.");
    }
}
