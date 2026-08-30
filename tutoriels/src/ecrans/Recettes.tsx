import { Entete } from "../ui/Entete";
import { BarreOnglets } from "../ui/BarreOnglets";
import { Barre } from "../ui/Barre";

export const Recettes: React.FC<{ montant: string }> = ({ montant }) => {
  return (
    <>
      <Entete titre="Recettes" sousTitre="30 jours glissants" role="Propriétaire" />
      <div style={{ padding: "16px 14px", backgroundColor: "#ffffff", borderBottom: "1px solid #d6dcd7" }}>
        <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, letterSpacing: "0.1em", color: "#6b7873" }}>
          ENCAISSÉ SUR MES VÉHICULES
        </div>
        <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 34, fontWeight: 600, lineHeight: 1.15, marginTop: 4 }}>
          {montant}
        </div>
        <div style={{ marginTop: 12 }}>
          <Barre part={41} gauche="Rentré · 795 000 Ar" droite="Attendu · 1 140 000 Ar" />
        </div>
      </div>

      <div style={{ display: "flex", borderBottom: "1px solid #d6dcd7", backgroundColor: "#ffffff" }}>
        {[
          { l: "Places vendues", v: "31" },
          { l: "Colis", v: "3" },
          { l: "Taux de remplissage", v: "58 %" },
        ].map((c) => (
          <div key={c.l} style={{ flex: 1, padding: "12px 14px", borderLeft: c.l === "Places vendues" ? "none" : "1px solid #e7ebe6" }}>
            <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.08em", color: "#6b7873" }}>
              {c.l.toUpperCase()}
            </div>
            <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 20, fontWeight: 600, marginTop: 4 }}>
              {c.v}
            </div>
          </div>
        ))}
      </div>

      <div style={{ padding: "14px 14px 0", fontFamily: "IBM Plex Mono, monospace", fontSize: 11, letterSpacing: "0.1em", color: "#6b7873" }}>
        PAR VÉHICULE
      </div>
      <div style={{ margin: "8px 10px 0", borderRadius: 8, border: "1px solid #d6dcd7", backgroundColor: "#ffffff", overflow: "hidden" }}>
        {[
          { v: "Crafter 2.5 TDI", m: "660 000 Ar" },
          { v: "Sprinter 313 CDI", m: "135 000 Ar" },
          { v: "Toyota Coaster", m: "0 Ar" },
        ].map((r, i) => (
          <div key={r.v} style={{ display: "flex", justifyContent: "space-between", padding: 12, borderTop: i === 0 ? "none" : "1px solid #e7ebe6", fontSize: 14 }}>
            <span>{r.v}</span>
            <span style={{ fontFamily: "IBM Plex Mono, monospace", fontWeight: 600 }}>{r.m}</span>
          </div>
        ))}
      </div>
      <BarreOnglets onglets={["Flotte", "Départs", "Recettes"]} actif={2} />
    </>
  );
};
