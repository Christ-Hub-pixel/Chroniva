/**
 * Chroniva Smart Currency Converter
 * Monnaie unique de référence : USD ($).
 * Détection intelligente et automatique du pays réel du visiteur (Géolocalisation IP + Fuseau horaire + Langue)
 * et conversion universelle en temps réel vers la devise locale (160+ devises).
 */
window.ChronivaCurrency = (function () {
  const BASE_USD = {
    m: { free: 0, plus: 3.99, pro: 7.99 },
    y: { free: 0, plus: 38.30, pro: 76.70 } // 12 mois inclus avec -20%
  };

  // Fallback rapide par fuseau horaire ou code région si hors-ligne / avant réponse IP
  const TZ_MAP = {
    "Africa/Abidjan": { code: "CI", currency: "XOF" },
    "Africa/Dakar": { code: "SN", currency: "XOF" },
    "Africa/Porto-Novo": { code: "BJ", currency: "XOF" },
    "Africa/Lome": { code: "TG", currency: "XOF" },
    "Africa/Ouagadougou": { code: "BF", currency: "XOF" },
    "Africa/Bamako": { code: "ML", currency: "XOF" },
    "Africa/Niamey": { code: "NE", currency: "XOF" },
    "Africa/Douala": { code: "CM", currency: "XAF" },
    "Africa/Libreville": { code: "GA", currency: "XAF" },
    "Africa/Brazzaville": { code: "CG", currency: "XAF" },
    "Africa/Kinshasa": { code: "CD", currency: "CDF" },
    "Africa/Lubumbashi": { code: "CD", currency: "CDF" },
    "Africa/Casablanca": { code: "MA", currency: "MAD" },
    "Africa/Tunis": { code: "TN", currency: "TND" },
    "Africa/Algiers": { code: "DZ", currency: "DZD" },
    "Africa/Lagos": { code: "NG", currency: "NGN" },
    "Africa/Accra": { code: "GH", currency: "GHS" },
    "Africa/Johannesburg": { code: "ZA", currency: "ZAR" },
    "Africa/Conakry": { code: "GN", currency: "GNF" },
    "Africa/Nairobi": { code: "KE", currency: "KES" },
    "Europe/Paris": { code: "FR", currency: "EUR" },
    "Europe/Brussels": { code: "BE", currency: "EUR" },
    "Europe/Luxembourg": { code: "LU", currency: "EUR" },
    "Europe/Berlin": { code: "DE", currency: "EUR" },
    "Europe/Madrid": { code: "ES", currency: "EUR" },
    "Europe/Rome": { code: "IT", currency: "EUR" },
    "Europe/Lisbon": { code: "PT", currency: "EUR" },
    "Europe/Amsterdam": { code: "NL", currency: "EUR" },
    "Europe/Zurich": { code: "CH", currency: "CHF" },
    "Europe/London": { code: "GB", currency: "GBP" },
    "America/Toronto": { code: "CA", currency: "CAD" },
    "America/Montreal": { code: "CA", currency: "CAD" },
    "America/Vancouver": { code: "CA", currency: "CAD" },
    "America/New_York": { code: "US", currency: "USD" },
    "America/Chicago": { code: "US", currency: "USD" },
    "America/Denver": { code: "US", currency: "USD" },
    "America/Los_Angeles": { code: "US", currency: "USD" }
  };

  const REGION_CURRENCY = {
    CI: "XOF", SN: "XOF", BJ: "XOF", TG: "XOF", BF: "XOF", ML: "XOF", NE: "XOF", GW: "XOF",
    CM: "XAF", GA: "XAF", CG: "XAF", TD: "XAF", CF: "XAF", GQ: "XAF",
    CD: "CDF", MA: "MAD", TN: "TND", DZ: "DZD", NG: "NGN", GH: "GHS", ZA: "ZAR", GN: "GNF", KE: "KES",
    FR: "EUR", BE: "EUR", LU: "EUR", DE: "EUR", ES: "EUR", IT: "EUR", PT: "EUR", NL: "EUR", IE: "EUR",
    CH: "CHF", GB: "GBP", CA: "CAD", US: "USD", BR: "BRL", JP: "JPY", CN: "CNY", IN: "INR", AU: "AUD"
  };

  // Taux de secours hors-ligne (pour 1 USD)
  const FALLBACK_RATES = {
    USD: 1, EUR: 0.92, XOF: 605, XAF: 605, CAD: 1.38, CHF: 0.88, GBP: 0.79,
    MAD: 9.9, TND: 3.1, DZD: 134, NGN: 1580, GHS: 15.2, ZAR: 18.2, CDF: 2850,
    GNF: 8600, KES: 129, BRL: 5.8, JPY: 154, CNY: 7.25, INR: 84, AUD: 1.54
  };

  const ZERO_DECIMAL_CURRENCIES = new Set([
    "XOF", "XAF", "XPF", "NGN", "DZD", "CDF", "GNF", "JPY", "KRW", "VND", "RWF", "BIF", "DJF", "KMF", "MGA", "CLP", "PYG"
  ]);

  let rates = { ...FALLBACK_RATES };
  let detectedVisitor = guessVisitorOffline();

  function getFrenchCountryName(code, fallbackName) {
    try {
      if (typeof Intl !== "undefined" && Intl.DisplayNames && code) {
        const dn = new Intl.DisplayNames(["fr"], { type: "region" });
        const label = dn.of(code.toUpperCase());
        if (label) return label;
      }
    } catch (_) {}
    return fallbackName || code || "International";
  }

  function guessVisitorOffline() {
    try {
      const tz = Intl.DateTimeFormat().resolvedOptions().timeZone || "";
      if (TZ_MAP[tz]) {
        const hit = TZ_MAP[tz];
        return { code: hit.code, name: getFrenchCountryName(hit.code), currency: hit.currency, source: "tz" };
      }
      const lang = (navigator.language || "").toUpperCase();
      const region = lang.includes("-") ? lang.split("-")[1] : "";
      if (region && REGION_CURRENCY[region]) {
        return { code: region, name: getFrenchCountryName(region), currency: REGION_CURRENCY[region], source: "lang" };
      }
    } catch (_) {}
    return { code: "US", name: getFrenchCountryName("US", "États-Unis"), currency: "USD", source: "default" };
  }

  async function detectVisitorAuto() {
    // 1. Cache IP valide 6 heures
    try {
      const cached = JSON.parse(localStorage.getItem("chroniva_geo_v2") || "null");
      if (cached && Date.now() - cached.ts < 6 * 3600 * 1000 && cached.visitor && cached.visitor.currency) {
        detectedVisitor = cached.visitor;
        return detectedVisitor;
      }
    } catch (_) {}

    // 2. Géolocalisation IP automatique (ipwho.is -> ipapi.co)
    const providers = [
      async () => {
        const res = await fetch("https://ipwho.is/");
        if (!res.ok) return null;
        const d = await res.json();
        if (!d || d.success === false || !d.country_code) return null;
        const curr = (d.currency && d.currency.code) || REGION_CURRENCY[d.country_code] || "USD";
        return {
          code: d.country_code,
          name: getFrenchCountryName(d.country_code, d.country),
          currency: curr.toUpperCase(),
          source: "ip"
        };
      },
      async () => {
        const res = await fetch("https://ipapi.co/json/");
        if (!res.ok) return null;
        const d = await res.json();
        if (!d || !d.country_code) return null;
        const curr = d.currency || REGION_CURRENCY[d.country_code] || "USD";
        return {
          code: d.country_code,
          name: getFrenchCountryName(d.country_code, d.country_name),
          currency: curr.toUpperCase(),
          source: "ip"
        };
      }
    ];

    for (const lookup of providers) {
      try {
        const result = await lookup();
        if (result && result.currency) {
          detectedVisitor = result;
          try {
            localStorage.setItem("chroniva_geo_v2", JSON.stringify({ ts: Date.now(), visitor: result }));
          } catch (_) {}
          return detectedVisitor;
        }
      } catch (_) {}
    }

    return detectedVisitor;
  }

  async function loadLiveRates() {
    try {
      const cached = JSON.parse(localStorage.getItem("chroniva_fx_usd") || "null");
      if (cached && Date.now() - cached.ts < 12 * 3600 * 1000 && cached.rates) {
        rates = { ...FALLBACK_RATES, ...cached.rates };
        return rates;
      }
      const res = await fetch("https://open.er-api.com/v6/latest/USD");
      if (res.ok) {
        const data = await res.json();
        if (data && data.rates) {
          rates = { ...FALLBACK_RATES, ...data.rates };
          try {
            localStorage.setItem("chroniva_fx_usd", JSON.stringify({ ts: Date.now(), rates: data.rates }));
          } catch (_) {}
        }
      }
    } catch (_) {}
    return rates;
  }

  async function initAuto() {
    await Promise.all([detectVisitorAuto(), loadLiveRates()]);
    return detectedVisitor;
  }

  function getCurrencyLabel(currencyCode) {
    if (currencyCode === "XOF" || currencyCode === "XAF") return "FCFA";
    return currencyCode;
  }

  function formatLocal(usdAmount, visitor) {
    const v = visitor || detectedVisitor;
    if (!v || !v.currency || v.currency === "USD") return "";
    const rate = rates[v.currency];
    if (!rate) return "";
    const raw = usdAmount * rate;

    if (v.currency === "XOF" || v.currency === "XAF") {
      return `≈ ${Math.round(raw).toLocaleString("fr-FR")} FCFA`;
    }

    const isZero = ZERO_DECIMAL_CURRENCIES.has(v.currency);
    try {
      const formatted = new Intl.NumberFormat("fr-FR", {
        style: "currency",
        currency: v.currency,
        minimumFractionDigits: isZero ? 0 : 2,
        maximumFractionDigits: isZero ? 0 : 2
      }).format(isZero ? Math.round(raw) : raw);
      return `≈ ${formatted}`;
    } catch (_) {
      const num = isZero
        ? Math.round(raw).toLocaleString("fr-FR")
        : raw.toLocaleString("fr-FR", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
      return `≈ ${num} ${v.currency}`;
    }
  }

  return {
    BASE_USD,
    initAuto,
    getVisitor: () => detectedVisitor,
    getCurrencyLabel,
    formatLocal
  };
})();
