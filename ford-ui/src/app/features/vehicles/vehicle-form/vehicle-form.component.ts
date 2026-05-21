import { Component, OnInit, inject, signal } from '@angular/core';
import { ActivatedRoute, Router, RouterModule } from '@angular/router';
import { ReactiveFormsModule, FormBuilder, Validators } from '@angular/forms';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { MatSnackBar, MatSnackBarModule } from '@angular/material/snack-bar';
import { VehicleService } from '../../../core/services/vehicle.service';

@Component({
  selector: 'app-vehicle-form',
  standalone: true,
  imports: [
    RouterModule, ReactiveFormsModule,
    MatFormFieldModule, MatInputModule, MatButtonModule,
    MatIconModule, MatProgressSpinnerModule, MatSnackBarModule,
  ],
  templateUrl: './vehicle-form.component.html',
  styleUrl: './vehicle-form.component.scss',
})
export class VehicleFormComponent implements OnInit {
  private fb = inject(FormBuilder);
  private vehicleService = inject(VehicleService);
  private route = inject(ActivatedRoute);
  private router = inject(Router);
  private snackBar = inject(MatSnackBar);

  editVin = signal<string | null>(null);
  loading = signal(false);
  saving = signal(false);

  get isEdit() { return !!this.editVin(); }

  form = this.fb.group({
    vin:            ['', [Validators.required, Validators.minLength(3), Validators.maxLength(17)]],
    make:           ['Ford', Validators.required],
    model:          ['', Validators.required],
    vehicleYear:    [new Date().getFullYear(), [Validators.required, Validators.min(1900), Validators.max(2030)]],
    currentMileage: [0, [Validators.required, Validators.min(0)]],
  });

  ngOnInit() {
    const vin = this.route.snapshot.paramMap.get('vin');
    if (vin) {
      this.editVin.set(vin);
      this.form.get('vin')!.disable();
      this.loading.set(true);
      this.vehicleService.getByVin(vin).subscribe({
        next: (v) => {
          this.form.patchValue(v);
          this.loading.set(false);
        },
        error: () => {
          this.snackBar.open('Veículo não encontrado.', 'Fechar', { duration: 4000 });
          this.router.navigate(['/vehicles']);
        },
      });
    }
  }

  submit() {
    if (this.form.invalid) return;
    this.saving.set(true);
    const value = { ...this.form.getRawValue() } as any;

    const request = this.isEdit
      ? this.vehicleService.update(this.editVin()!, value)
      : this.vehicleService.create(value);

    request.subscribe({
      next: () => {
        this.snackBar.open(
          this.isEdit ? 'Veículo atualizado com sucesso.' : 'Veículo cadastrado com sucesso.',
          'OK', { duration: 3000 }
        );
        this.router.navigate(['/vehicles']);
      },
      error: () => {
        this.snackBar.open('Erro ao salvar veículo.', 'Fechar', { duration: 4000 });
        this.saving.set(false);
      },
    });
  }
}
