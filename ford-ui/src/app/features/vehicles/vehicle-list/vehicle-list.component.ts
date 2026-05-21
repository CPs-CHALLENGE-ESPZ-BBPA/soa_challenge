import { Component, OnInit, inject, signal, computed } from '@angular/core';
import { RouterModule } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { MatTableModule } from '@angular/material/table';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { MatInputModule } from '@angular/material/input';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { MatSnackBar, MatSnackBarModule } from '@angular/material/snack-bar';
import { MatDialog, MatDialogModule } from '@angular/material/dialog';
import { MatTooltipModule } from '@angular/material/tooltip';
import { DecimalPipe } from '@angular/common';
import { VehicleService } from '../../../core/services/vehicle.service';
import { Vehicle } from '../../../core/models/vehicle.model';
import { ConfirmDialogComponent } from '../../../shared/confirm-dialog/confirm-dialog.component';

@Component({
  selector: 'app-vehicle-list',
  standalone: true,
  imports: [
    RouterModule, FormsModule, DecimalPipe,
    MatTableModule, MatButtonModule, MatIconModule,
    MatInputModule, MatFormFieldModule, MatProgressSpinnerModule,
    MatSnackBarModule, MatDialogModule, MatTooltipModule,
  ],
  templateUrl: './vehicle-list.component.html',
  styleUrl: './vehicle-list.component.scss',
})
export class VehicleListComponent implements OnInit {
  private vehicleService = inject(VehicleService);
  private snackBar = inject(MatSnackBar);
  private dialog = inject(MatDialog);

  vehicles = signal<Vehicle[]>([]);
  filterText = signal('');
  loading = signal(false);

  displayedColumns = ['vin', 'make', 'model', 'vehicleYear', 'currentMileage', 'actions'];

  filteredVehicles = computed(() => {
    const filter = this.filterText().toLowerCase();
    if (!filter) return this.vehicles();
    return this.vehicles().filter(
      (v) =>
        v.vin.toLowerCase().includes(filter) ||
        v.model.toLowerCase().includes(filter) ||
        v.make.toLowerCase().includes(filter)
    );
  });

  ngOnInit() {
    this.load();
  }

  load() {
    this.loading.set(true);
    this.vehicleService.getAll().subscribe({
      next: (data) => {
        this.vehicles.set(data);
        this.loading.set(false);
      },
      error: () => {
        this.snackBar.open('Erro ao carregar veículos.', 'Fechar', { duration: 4000 });
        this.loading.set(false);
      },
    });
  }

  confirmDelete(vehicle: Vehicle) {
    this.dialog
      .open(ConfirmDialogComponent, {
        data: { title: 'Remover Veículo', message: `Deseja remover o veículo ${vehicle.vin}?` },
      })
      .afterClosed()
      .subscribe((confirmed) => {
        if (confirmed) this.delete(vehicle.vin);
      });
  }

  delete(vin: string) {
    this.vehicleService.delete(vin).subscribe({
      next: () => {
        this.vehicles.update((list) => list.filter((v) => v.vin !== vin));
        this.snackBar.open('Veículo removido com sucesso.', 'OK', { duration: 3000 });
      },
      error: () =>
        this.snackBar.open('Erro ao remover veículo.', 'Fechar', { duration: 4000 }),
    });
  }
}
