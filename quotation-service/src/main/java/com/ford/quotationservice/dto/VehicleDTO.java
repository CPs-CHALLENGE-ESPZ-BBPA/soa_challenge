package com.ford.quotationservice.dto;

import lombok.Data;

@Data
public class VehicleDTO {
    private String vin;
    private String model;
    private Long currentMileage;
}
