<?php

namespace App\Http\Controllers\Api\V1\Pro;

use App\Exceptions\ApiException;
use App\Http\Controllers\Controller;
use App\Services\Finance\CaregiverLedger;
use Carbon\CarbonImmutable;
use Dedoc\Scramble\Attributes\Group;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Activité du soignant, pour le graphique de son accueil : missions réalisées par semaine,
 * chiffres du mois en cours (espèces encaissées et remises, rémunération saisie par le
 * comptable). Aucune donnée de patient ; aucun calcul de rémunération.
 */
#[Group('Professionnel — activité', weight: 25)]
class ActivityController extends Controller
{
    /**
     * Mon activité
     *
     * `weeks` : les huit dernières semaines (lundi à dimanche, heure de Nador), la semaine en
     * cours comprise. `month` : le mois en cours ; `remuneration` est nul tant que le comptable
     * ne l'a pas saisie. `cash_to_hand_over` : espèces encore détenues pour l'agence, tous mois
     * confondus. Montants en centimes de dirham.
     */
    public function show(Request $request, CaregiverLedger $ledger): JsonResponse
    {
        // Relu en base : l'état du dossier change par le back-office.
        $professional = $request->user()->professional()->first();
        if (! $professional) {
            throw new ApiException('professional_profile_required', 403);
        }

        $period = CaregiverLedger::currentPeriod();
        $summary = $ledger->summary($professional->id, $period);
        $weeks = $ledger->weeks($professional->id, CarbonImmutable::now());

        return response()->json([
            'data' => [
                'weeks' => $weeks,
                'month' => [
                    'period' => $period,
                    'missions' => $summary['missions'],
                    'minutes' => $ledger->minutes($professional->id, $period),
                    'cash_collected' => $summary['collected'],
                    'cash_handed_over' => $summary['handed_over'],
                    'remuneration' => $summary['remuneration'],
                ],
                'cash_to_hand_over' => $summary['balance'],
            ],
        ]);
    }
}
