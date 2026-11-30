/**
 * Chroniva Currency Converter
 * Monnaie unique de référence : USD ($).
 * Conversion automatique selon le pays de l'utilisateur avec taux de change en direct + secours hors-ligne.
 */
window.ChronivaCurrency = (function () {
  const BASE_USD = {
    m: { free: 0, plus: 3.99, pro: 7.99 },
    y: { free: 0, plus: 38.30, pro: 76.70 } // 12 mois avec -20%
  };

  const COUNTRIES = [
    { code: "CI", name: "Côte d'Ivoire", currency: "XOF", symbol: "FCFA", tz: ["Africa/Abidjan"] },
    { code: "SN", name: "Sénégal", currency: "XOF", symbol: "FCFA", tz: ["Africa/Dakar"] },
    { code: "BJ", name: "Bénin", currency: "XOF", symbol: "FCFA", tz: ["Africa/Porto-Novo"] },
    { code: "TG", name: "Togo", currency: "XOF", symbol: "FCFA", tz: ["Africa/Lome"] },
    { code: "BF", name: "Burkina Faso", currency: "XOF", symbol: "FCFA", tz: ["Africa/Ouagadougou"] },
    { code: "ML", name: "Mali", currency: "XOF", symbol: "FCFA", tz: ["Africa/Bamako"] },
    { code: "CM", name: "Cameroun", currency: "XAF", symbol: "FCFA", tz: ["Africa/Douala"] },
    { code: "GA", name: "Gabon", currency: "XAF", symbol: "FCFA", tz: ["Africa/Libreville"] },
    { code: "CD", name: "RD Congo", currency: "CDF", symbol: "CDF", tz: ["Africa/Kinshasa", "Africa/Lubumbashi"] },
    { code: "MA", name: "Maroc", currency: "MAD", symbol: "MAD", tz: ["Africa/Casablanca"] },
    { code: "TN", name: "Tunisie", currency: "TND", symbol: "TND", tz: ["Africa/Tunis"] },
    { code: "DZ", name: "Algérie", currency: "DZD", symbol: "DZD", tz: ["Africa/Algiers"] },
    { code: "NG", name: "Nigéria", currency: "NGN", symbol: "₦", tz: ["Africa/Lagos"] },
    { code: "GH", name: "Ghana", currency: "GHS", symbol: "GH₵", tz: ["Africa/Accra"] },
    { code: "ZA", name: "Afrique du Sud", currency: "ZAR", symbol: "R", tz: ["Africa/Johannesburg"] },
    { code: "FR", name: "France", currency: "EUR", symbol: "€", tz: ["Europe/Paris"] },
    { code: "BE", name: "Belgique", currency: "EUR", symbol: "€", tz: ["Europe/Brussels"] },
    { code: "CH", name: "Suisse", currency: "CHF", symbol: "CHF", tz: ["Europe/Zurich"] },
    { code: "GB", name: "Royaume-Uni", currency: "GBP", symbol: "£", tz: ["Europe/London"] },
    { code: "CA", name: "Canada", currency: "CAD", symbol: "CA$", tz: ["America/Toronto", "America/Montreal", "America/Vancouver"] },
    { code: "US", name: "États-Unis", currency: "USD", symbol: "$", tz: ["America/New_York", "America/Chicago", "America/Los_Angeles"] }
  ];

  // Taux de secours si hors-ligne (pour 1 USD)
  const FALLBACK_RATES = {
    USD: 1,
    EUR: 0.92,
    XOF: 605,
    XAF: 605,
    CAD: 1.38,
    CHF: 0.88,
    GBP: 0.79,
    MAD: 9.9,
    TND: 3.1,
    DZD: 134,
    NGN: 1580,
    GHS: 15.2,
    ZAR: 18.2,
    CDF: 2850
  };

  let rates = { ...FALLBACK_RATES };

  function detectCountryCode() {
    const saved = localStorage.getItem("chroniva_country");
    if (saved && COUNTRIES.some((c) => c.code === saved)) return saved;
    try {
      const tz = Intl.DateTimeFormat().resolvedOptions().timeZone || "";
      const byTz = COUNTRIES.find((c) => c.tz.includes(tz));
      if (byTz) return byTz.code;
      const lang = (navigator.language || "").toUpperCase();
      const region = lang.includes("-") ? lang.split("-")[1] : "";
      const byRegion = COUNTRIES.find((c) => c.code === region);
      if (byRegion) return byRegion.code;
    } catch (_) {}
    return "US";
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
          localStorage.setItem("chroniva_fx_usd", JSON.stringify({ ts: Date.now(), rates: data.rates }));
        }
      }
    } catch (_) {
      // Garde FALLBACK_RATES hors-ligne
    }
    return rates;
  }

  function formatLocal(usdAmount, country) {
    if (!country || country.currency === "USD") return "";
    const rate = rates[country.currency] || 1;
    const raw = usdAmount * rate;
    const isZeroDecimal = ["XOF", "XAF", "NGN", "DZD", "CDF"].includes(country.currency);
    const formatted = isZeroDecimal
      ? Math.round(raw).toLocaleString("fr-FR")
      : raw.toLocaleString("fr-FR", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
    return `≈ ${formatted} ${country.symbol}`;
  }

  return {
    BASE_USD,
    COUNTRIES,
    detectCountryCode,
    loadLiveRates,
    formatLocal,
    getCountry(code) {
      return COUNTRIES.find((c) => c.code === code) || COUNTRIES[COUNTRIES.length - 1];
    }
  };
})();
