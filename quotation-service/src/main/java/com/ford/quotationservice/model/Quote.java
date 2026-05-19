package com.ford.quotationservice.model;

import jakarta.persistence.*;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;

@Entity
@Table(name = "quotes")
@Data
public class Quote {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String vin;
    private String serviceName;
    private BigDecimal totalPrice;
    private LocalDate expirationDate;
    private String status = "OPEN";
}
