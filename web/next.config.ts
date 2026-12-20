import type { NextConfig } from 'next';

// Une seule adresse pour les moteurs : `www` renvoie vers le domaine nu déclaré dans NEXT_PUBLIC_SITE_URL.
const site = process.env.NEXT_PUBLIC_SITE_URL?.trim().replace(/\/$/, '');
const host = site ? new URL(site).host : '';

const config: NextConfig = {
  poweredByHeader: false,
  async redirects() {
    return [
      ...(host && !host.startsWith('localhost') && !host.startsWith('www.')
        ? [
            {
              source: '/:path*',
              has: [{ type: 'host' as const, value: `www.${host}` }],
              destination: `${site}/:path*`,
              permanent: true,
            },
          ]
        : []),
      // La racine renvoie vers le français, langue par défaut du projet.
      { source: '/', destination: '/fr', permanent: false },
    ];
  },
  async headers() {
    return [
      {
        source: '/:path*',
        headers: [
          { key: 'X-Content-Type-Options', value: 'nosniff' },
          { key: 'X-Frame-Options', value: 'DENY' },
          { key: 'Referrer-Policy', value: 'strict-origin-when-cross-origin' },
          { key: 'Permissions-Policy', value: 'camera=(), microphone=(), geolocation=(self)' },
          // Site de démonstration (SITE_NOINDEX=1) : visible par qui a l'adresse, jamais indexé.
          ...(process.env.SITE_NOINDEX === '1' ? [{ key: 'X-Robots-Tag', value: 'noindex, nofollow' }] : []),
          // HTTPS seulement, une fois en ligne : sans effet en local (les navigateurs l'ignorent en HTTP).
          ...(process.env.NODE_ENV === 'production'
            ? [{ key: 'Strict-Transport-Security', value: 'max-age=31536000; includeSubDomains' }]
            : []),
        ],
      },
    ];
  },
};

export default config;
