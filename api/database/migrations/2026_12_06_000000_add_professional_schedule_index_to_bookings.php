<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Le relevé d'activité et le planning lisent les réservations d'un soignant sur une période :
 * l'index (soignant, date du soin) évite de parcourir toutes ses réservations.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('bookings', function (Blueprint $table) {
            $table->index(['professional_id', 'scheduled_at']);
        });
    }

    public function down(): void
    {
        Schema::table('bookings', function (Blueprint $table) {
            $table->dropIndex(['professional_id', 'scheduled_at']);
        });
    }
};
