import { Component, OnInit, inject, signal } from '@angular/core';
import { RouterModule } from '@angular/router';
import { MatTableModule } from '@angular/material/table';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { MatSelectModule } from '@angular/material/select';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { MatSnackBar, MatSnackBarModule } from '@angular/material/snack-bar';
import { MatDialog, MatDialogModule } from '@angular/material/dialog';
import { MatTooltipModule } from '@angular/material/tooltip';
import { MatChipsModule } from '@angular/material/chips';
import { CurrencyPipe, DatePipe } from '@angular/common';
import { QuoteService } from '../../../core/services/quote.service';
import { Quote } from '../../../core/models/quote.model';
import { ConfirmDialogComponent } from '../../../shared/confirm-dialog/confirm-dialog.component';

@Component({
  selector: 'app-quote-list',
  standalone: true,
  imports: [
    RouterModule, CurrencyPipe, DatePipe,
    MatTableModule, MatButtonModule, MatIconModule, MatSelectModule,
    MatFormFieldModule, MatProgressSpinnerModule,
    MatSnackBarModule, MatDialogModule, MatTooltipModule, MatChipsModule,
  ],
  templateUrl: './quote-list.component.html',
  styleUrl: './quote-list.component.scss',
})
export class QuoteListComponent implements OnInit {
  private quoteService = inject(QuoteService);
  private snackBar = inject(MatSnackBar);
  private dialog = inject(MatDialog);

  quotes = signal<Quote[]>([]);
  loading = signal(false);

  displayedColumns = ['id', 'vin', 'serviceName', 'totalPrice', 'expirationDate', 'status', 'actions'];

  statusOptions = ['OPEN', 'APPROVED', 'EXPIRED', 'CANCELLED'];

  ngOnInit() {
    this.load();
  }

  load() {
    this.loading.set(true);
    this.quoteService.getAll().subscribe({
      next: (data) => {
        this.quotes.set(data);
        this.loading.set(false);
      },
      error: () => {
        this.snackBar.open('Erro ao carregar orçamentos.', 'Fechar', { duration: 4000 });
        this.loading.set(false);
      },
    });
  }

  updateStatus(quote: Quote, newStatus: string) {
    this.quoteService.updateStatus(quote.id, newStatus).subscribe({
      next: (updated) => {
        this.quotes.update((list) =>
          list.map((q) => (q.id === updated.id ? updated : q))
        );
        this.snackBar.open('Status atualizado.', 'OK', { duration: 3000 });
      },
      error: () =>
        this.snackBar.open('Erro ao atualizar status.', 'Fechar', { duration: 4000 }),
    });
  }

  confirmDelete(quote: Quote) {
    this.dialog
      .open(ConfirmDialogComponent, {
        data: {
          title: 'Cancelar Orçamento',
          message: `Deseja remover o orçamento #${quote.id} (${quote.vin})?`,
        },
      })
      .afterClosed()
      .subscribe((confirmed) => {
        if (confirmed) this.delete(quote.id);
      });
  }

  delete(id: number) {
    this.quoteService.delete(id).subscribe({
      next: () => {
        this.quotes.update((list) => list.filter((q) => q.id !== id));
        this.snackBar.open('Orçamento removido.', 'OK', { duration: 3000 });
      },
      error: () =>
        this.snackBar.open('Erro ao remover orçamento.', 'Fechar', { duration: 4000 }),
    });
  }

  statusColor(status: string): string {
    switch (status) {
      case 'APPROVED': return 'accent';
      case 'EXPIRED':
      case 'CANCELLED': return 'warn';
      default: return 'primary';
    }
  }
}
