package com.ford.quotationservice.controller;

import com.ford.quotationservice.model.Quote;
import com.ford.quotationservice.service.QuoteService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/quotes")
@RequiredArgsConstructor
@Tag(name = "Quotation Controller", description = "Motor de orçamentos integrados")
public class QuotationController {

    private final QuoteService service;

    @Operation(summary = "Lista todos os orçamentos")
    @GetMapping
    public List<Quote> findAll() {
        return service.findAll();
    }

    @Operation(summary = "Gera um novo orçamento validando o VIN no vehicle-service")
    @PostMapping
    public Quote create(@RequestParam String vin, @RequestParam String serviceName) {
        return service.createQuote(vin, serviceName);
    }

    @Operation(summary = "Atualiza o status de um orçamento (ex: APPROVED, EXPIRED)")
    @PutMapping("/{id}")
    public Quote updateStatus(@PathVariable Long id, @RequestParam String status) {
        return service.updateStatus(id, status);
    }

    @Operation(summary = "Remove um orçamento (cancelamento)")
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        service.delete(id);
    }
}
