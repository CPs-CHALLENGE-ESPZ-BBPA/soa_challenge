package com.ford.vehicleservice.service;

import com.ford.vehicleservice.exception.VehicleNotFoundException;
import com.ford.vehicleservice.model.Vehicle;
import com.ford.vehicleservice.repository.VehicleRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class VehicleService {

    private final VehicleRepository repository;

    public List<Vehicle> findAll() {
        return repository.findAll();
    }

    public Vehicle findByVin(String vin) {
        return repository.findById(vin)
                .orElseThrow(() -> new VehicleNotFoundException(vin));
    }

    public Vehicle save(Vehicle vehicle) {
        return repository.save(vehicle);
    }

    public Vehicle update(String vin, Vehicle vehicleDetails) {
        Vehicle vehicle = findByVin(vin);
        vehicle.setModel(vehicleDetails.getModel());
        vehicle.setVehicleYear(vehicleDetails.getVehicleYear());
        vehicle.setCurrentMileage(vehicleDetails.getCurrentMileage());
        return repository.save(vehicle);
    }

    public void delete(String vin) {
        findByVin(vin);
        repository.deleteById(vin);
    }
}
