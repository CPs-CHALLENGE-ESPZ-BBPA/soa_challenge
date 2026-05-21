import { Routes } from '@angular/router';

export const routes: Routes = [
  { path: '', redirectTo: 'vehicles', pathMatch: 'full' },
  {
    path: 'vehicles',
    loadComponent: () =>
      import('./features/vehicles/vehicle-list/vehicle-list.component').then(
        (m) => m.VehicleListComponent
      ),
  },
  {
    path: 'vehicles/new',
    loadComponent: () =>
      import('./features/vehicles/vehicle-form/vehicle-form.component').then(
        (m) => m.VehicleFormComponent
      ),
  },
  {
    path: 'vehicles/:vin/edit',
    loadComponent: () =>
      import('./features/vehicles/vehicle-form/vehicle-form.component').then(
        (m) => m.VehicleFormComponent
      ),
  },
  {
    path: 'vehicles/:vin',
    loadComponent: () =>
      import('./features/vehicles/vehicle-detail/vehicle-detail.component').then(
        (m) => m.VehicleDetailComponent
      ),
  },
  {
    path: 'quotes',
    loadComponent: () =>
      import('./features/quotes/quote-list/quote-list.component').then(
        (m) => m.QuoteListComponent
      ),
  },
  {
    path: 'quotes/new',
    loadComponent: () =>
      import('./features/quotes/quote-form/quote-form.component').then(
        (m) => m.QuoteFormComponent
      ),
  },
];
