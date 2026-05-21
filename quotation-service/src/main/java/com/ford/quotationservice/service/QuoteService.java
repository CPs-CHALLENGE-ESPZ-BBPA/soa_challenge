package com.ford.quotationservice.service;

import com.ford.quotationservice.client.VehicleClient;
import com.ford.quotationservice.dto.VehicleDTO;
import com.ford.quotationservice.model.Quote;
import com.ford.quotationservice.repository.QuoteRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
public class QuoteService {

    private final QuoteRepository repository;
    private final VehicleClient vehicleClient;

    public List<Quote> findAll() {
        return repository.findAll();
    }

    public Quote createQuote(String vin, String serviceName) {
        // INTEGRAÇÃO SOA: Chama o vehicle-service
        // Se o veículo não existir, o Feign lançará uma exceção (tratar no GlobalHandler)
        VehicleDTO vehicle = vehicleClient.getVehicleByVin(vin);

        // Lógica de Preço (Simulada para simplificar, mas poderia vir do DB)
        BigDecimal price = serviceName.equalsIgnoreCase("TROCA_OLEO") 
                           ? new BigDecimal("250.00") 
                           : new BigDecimal("600.00");

        Quote quote = new Quote();
        quote.setVin(vehicle.getVin());
        quote.setServiceName(serviceName);
        quote.setTotalPrice(price);
        quote.setExpirationDate(LocalDate.now().plusDays(7));
        
        return repository.save(quote);
    }

    public Quote updateStatus(Long id, String status) {
        Quote quote = repository.findById(id)
                .orElseThrow(() -> new RuntimeException("Orçamento não encontrado"));
        quote.setStatus(status.toUpperCase());
        return repository.save(quote);
    }

    public void delete(Long id) {
        repository.deleteById(id);
    }
}
