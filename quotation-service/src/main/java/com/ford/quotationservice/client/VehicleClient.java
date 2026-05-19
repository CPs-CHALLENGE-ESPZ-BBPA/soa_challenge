package com.ford.quotationservice.client;

import com.ford.quotationservice.dto.VehicleDTO;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

@FeignClient(name = "vehicle-client", url = "http://localhost:8081/api/vehicles")
public interface VehicleClient {

    @GetMapping("/{vin}")
    VehicleDTO getVehicleByVin(@PathVariable("vin") String vin);
}
