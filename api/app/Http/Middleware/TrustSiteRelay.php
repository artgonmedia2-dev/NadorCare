<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Le site public appelle l'API depuis son serveur : sans cela, tous ses visiteurs partageraient une
 * seule adresse, donc les mêmes limites d'envoi. Le site donne l'adresse du visiteur, crue seulement
 * si elle est accompagnée de la clé partagée.
 */
class TrustSiteRelay
{
    public function handle(Request $request, Closure $next): Response
    {
        $key = (string) config('nadorcare.site_relay_key');
        $visitor = $request->header('X-Site-Visitor-Ip');

        if ($key !== ''
            && hash_equals($key, (string) $request->header('X-Site-Relay-Key'))
            && filter_var($visitor, FILTER_VALIDATE_IP)) {
            $request->server->set('REMOTE_ADDR', $visitor);
        }

        return $next($request);
    }
}
