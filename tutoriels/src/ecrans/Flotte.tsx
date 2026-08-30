import { Entete } from "../ui/Entete";
import { BarreOnglets } from "../ui/BarreOnglets";

const flotte = [
  { imm: "3310 TAF", modele: "Toyota Coaster", gabarit: "Sur mesure · 16 places", prochain: "Non programmé", verrou: null },
  { imm: "8932 TBA", modele: "Volkswagen Crafter 2.5 TDI", gabarit: "Sprinter · 19 places", prochain: "Prochain : 30 août, 09:30 → Mahajanga", verrou: "16 billets en cours · fiche verrouillée" },
  { imm: "4521 TAB", modele: "Mercedes-Benz Sprinter 313 CDI", gabarit: "Sprinter · 19 places", prochain: "Prochain : 30 août, 10:00 → Toamasina", verrou: "3 billets en cours · fiche verrouillée" },
];

export const Flotte: React.FC = () => {
  return (
    <>
      <Entete titre="Ma flotte" sousTitre="3 véhicules · 54 places" role="Propriétaire" />
      <div style={{ margin: 10, borderRadius: 8, border: "1px solid #d6dcd7", backgroundColor: "#ffffff", overflow: "hidden" }}>
        {flotte.map((v, i) => (
          <div key={v.imm} style={{ padding: 12, borderTop: i === 0 ? "none" : "1px solid #e7ebe6" }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start", gap: 8 }}>
              <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 13, fontWeight: 600 }}>{v.imm}</span>
              <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.08em", color: "#0e5b4a", backgroundColor: "#dde9e4", borderRadius: 4, padding: "3px 6px" }}>
                EN SERVICE
              </span>
            </div>
            <div style={{ fontSize: 14, marginTop: 4 }}>{v.modele}</div>
            <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, color: "#6b7873" }}>{v.gabarit}</div>
            <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, color: "#6b7873", marginTop: 2 }}>{v.prochain}</div>
            {v.verrou ? (
              <div style={{ fontSize: 11, color: "#8a6318", marginTop: 4 }}>{v.verrou}</div>
            ) : null}
            <div style={{ display: "flex", gap: 8, marginTop: 10 }}>
              <div style={{ height: 40, padding: "0 16px", borderRadius: 5, border: "1px solid #b9c3bd", backgroundColor: "#ffffff", display: "flex", alignItems: "center", fontSize: 14, fontWeight: 600, opacity: v.verrou ? 0.45 : 1 }}>
                Modifier
              </div>
              <div style={{ height: 40, padding: "0 10px", borderRadius: 5, display: "flex", alignItems: "center", fontSize: 14, fontWeight: 600, color: "#9c3526", opacity: v.verrou ? 0.45 : 1 }}>
                Retirer
              </div>
            </div>
          </div>
        ))}
      </div>
      <BarreOnglets onglets={["Flotte", "Départs", "Recettes"]} actif={0} />
    </>
  );
};
