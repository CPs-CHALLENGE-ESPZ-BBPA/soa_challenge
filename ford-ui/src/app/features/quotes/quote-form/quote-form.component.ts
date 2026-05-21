import { Component, OnInit, inject, signal } from '@angular/core';
import { Router, RouterModule } from '@angular/router';
import { ReactiveFormsModule, FormBuilder, Validators } from '@angular/forms';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatSelectModule } from '@angular/material/select';
import { MatAutocompleteModule } from '@angular/material/autocomplete';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { MatSnackBar, MatSnackBarModule } from '@angular/material/snack-bar';
import { VehicleService } from '../../../core/services/vehicle.service';
import { QuoteService } from '../../../core/services/quote.service';
import { Vehicle } from '../../../core/models/vehicle.model';

@Component({
  selector: 'app-quote-form',
  standalone: true,
  imports: [
    RouterModule, ReactiveFormsModule,
    MatFormFieldModule, MatInputModule, MatSelectModule, MatAutocompleteModule,
    MatButtonModule, MatIconModule, MatProgressSpinnerModule, MatSnackBarModule,
  ],
  templateUrl: './quote-form.component.html',
  styleUrl: './quote-form.component.scss',
})
export class QuoteFormComponent implements OnInit {
  private fb = inject(FormBuilder);
  private vehicleService = inject(VehicleService);
  private quoteService = inject(QuoteService);
  private router = inject(Router);
  private snackBar = inject(MatSnackBar);

  vehicles = signal<Vehicle[]>([]);
  filteredVehicles = signal<Vehicle[]>([]);
  saving = signal(false);

  serviceOptions = [
    { value: 'TROCA_OLEO', label: 'Troca de Óleo — R$ 250,00' },
    { value: 'REVISAO_COMPLETA', label: 'Revisão Completa — R$ 600,00' },
  ];

  form = this.fb.group({
    vin: ['', Validators.required],
    serviceName: ['', Validators.required],
  });

  ngOnInit() {
    this.vehicleService.getAll().subscribe({
      next: (data) => {
        this.vehicles.set(data);
        this.filteredVehicles.set(data);
      },
    });

    this.form.get('vin')!.valueChanges.subscribe((val) => {
      const filter = (val ?? '').toLowerCase();
      this.filteredVehicles.set(
        this.vehicles().filter(
          (v) =>
            v.vin.toLowerCase().includes(filter) ||
            v.model.toLowerCase().includes(filter)
        )
      );
    });
  }

  submit() {
    if (this.form.invalid) return;
    const { vin, serviceName } = this.form.value;
    this.saving.set(true);
    this.quoteService.create(vin!, serviceName!).subscribe({
      next: () => {
        this.snackBar.open('Orçamento criado com sucesso.', 'OK', { duration: 3000 });
        this.router.navigate(['/quotes']);
      },
      error: (err) => {
        const msg =
          err?.status === 404
            ? 'VIN não encontrado no serviço de veículos.'
            : 'Erro ao criar orçamento.';
        this.snackBar.open(msg, 'Fechar', { duration: 5000 });
        this.saving.set(false);
      },
    });
  }

  displayVin(vehicle: Vehicle | string | null): string {
    if (!vehicle) return '';
    if (typeof vehicle === 'string') return vehicle;
    return `${vehicle.vin} — ${vehicle.make} ${vehicle.model}`;
  }
}
