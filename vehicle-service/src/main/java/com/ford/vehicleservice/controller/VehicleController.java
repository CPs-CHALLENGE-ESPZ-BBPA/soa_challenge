package com.ford.vehicleservice.controller;

import com.ford.vehicleservice.model.Vehicle;
import com.ford.vehicleservice.service.VehicleService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/vehicles")
@RequiredArgsConstructor
@Tag(name = "Vehicle Controller", description = "Gerenciamento da frota de veículos Ford")
public class VehicleController {

    private final VehicleService service;

    @Operation(summary = "Lista todos os veículos cadastrados")
    @GetMapping
    public List<Vehicle> findAll() {
        return service.findAll();
    }

    @Operation(summary = "Busca um veículo pelo seu VIN (Chassi)")
    @ApiResponse(responseCode = "200", description = "Veículo encontrado")
    @ApiResponse(responseCode = "404", description = "Veículo não localizado")
    @GetMapping("/{vin}")
    public Vehicle findByVin(@PathVariable String vin) {
        return service.findByVin(vin);
    }

    @Operation(summary = "Cadastra um novo veículo Ford")
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Vehicle save(@RequestBody Vehicle vehicle) {
        return service.save(vehicle);
    }

    @Operation(summary = "Atualiza dados de um veículo (ex: quilometragem)")
    @ApiResponse(responseCode = "200", description = "Veículo atualizado")
    @ApiResponse(responseCode = "404", description = "Veículo não localizado")
    @PutMapping("/{vin}")
    public Vehicle update(@PathVariable String vin, @RequestBody Vehicle vehicleDetails) {
        return service.update(vin, vehicleDetails);
    }

    @Operation(summary = "Remove um veículo da base de dados")
    @ApiResponse(responseCode = "204", description = "Veículo removido")
    @ApiResponse(responseCode = "404", description = "Veículo não localizado")
    @DeleteMapping("/{vin}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable String vin) {
        service.delete(vin);
    }
}
