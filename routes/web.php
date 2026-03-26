<?php

use App\Http\Controllers\Auth\LoginController;
use App\Http\Controllers\CustomerController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\JobController;
use App\Http\Controllers\OrderController;
use App\Http\Controllers\ProductController;
use App\Http\Controllers\StoreController;
use Illuminate\Support\Facades\Route;

Route::get('/', fn () => redirect('/dashboard'));

Route::get('/login', [LoginController::class, 'show'])->name('login');

Route::get('/dashboard', [DashboardController::class, 'index'])->name('dashboard');
Route::get('/customers', [CustomerController::class, 'index'])->name('customers');
Route::get('/orders', [OrderController::class, 'index'])->name('orders');
Route::get('/products', [ProductController::class, 'index'])->name('products');
Route::get('/stores', [StoreController::class, 'index'])->name('stores');
Route::get('/jobs', [JobController::class, 'index'])->name('jobs');
