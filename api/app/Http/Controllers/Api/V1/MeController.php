<?php

namespace App\Http\Controllers\Api\V1;

use App\Actions\Account\DeleteAccount;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\UpdateMeRequest;
use App\Http\Resources\Api\V1\UserResource;
use Dedoc\Scramble\Attributes\Group;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

#[Group('Compte', weight: 2)]
class MeController extends Controller
{
    /**
     * Mon compte
     */
    public function show(Request $request): UserResource
    {
        return new UserResource($request->user());
    }

    /**
     * Modifier mon nom ou ma langue
     */
    public function update(UpdateMeRequest $request): UserResource
    {
        $request->user()->update($request->validated());

        return new UserResource($request->user());
    }

    /**
     * Supprimer mon compte
     *
     * Définitif, réservé à l'application patient. Efface l'identité, les contacts et les adresses ;
     * les comptes rendus des soins réalisés sont conservés. Refusé (409) tant qu'un soin est prévu,
     * en cours ou en litige.
     */
    public function destroy(Request $request, DeleteAccount $delete): Response
    {
        $delete->handle($request->user());

        return response()->noContent();
    }
}
