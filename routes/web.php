<?php

use Illuminate\Support\Facades\Route;
use Inertia\Inertia;

Route::get('/', fn () => redirect('/dashboard'));

Route::get('/login', fn () => Inertia::render('Auth/Login'))->name('login');

Route::get('/dashboard', fn () => Inertia::render('Dashboard'))->name('dashboard');
Route::get('/customers', fn () => Inertia::render('Customers/Index'))->name('customers');
Route::get('/orders', fn () => Inertia::render('Orders/Index'))->name('orders');
Route::get('/products', fn () => Inertia::render('Products/Index'))->name('products');
Route::get('/stores', fn () => Inertia::render('Stores/Index'))->name('stores');
Route::get('/jobs', fn () => Inertia::render('Jobs/Index'))->name('jobs');
