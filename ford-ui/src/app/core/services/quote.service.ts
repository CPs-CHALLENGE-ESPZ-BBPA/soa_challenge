import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { Quote } from '../models/quote.model';

@Injectable({ providedIn: 'root' })
export class QuoteService {
  private readonly http = inject(HttpClient);
  private readonly baseUrl = '/api/quotes';

  getAll(): Observable<Quote[]> {
    return this.http.get<Quote[]>(this.baseUrl);
  }

  create(vin: string, serviceName: string): Observable<Quote> {
    const params = new HttpParams().set('vin', vin).set('serviceName', serviceName);
    return this.http.post<Quote>(this.baseUrl, null, { params });
  }

  updateStatus(id: number, status: string): Observable<Quote> {
    const params = new HttpParams().set('status', status);
    return this.http.put<Quote>(`${this.baseUrl}/${id}`, null, { params });
  }

  delete(id: number): Observable<void> {
    return this.http.delete<void>(`${this.baseUrl}/${id}`);
  }
}
