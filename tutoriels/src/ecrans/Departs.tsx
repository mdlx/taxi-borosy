import { Entete } from "../ui/Entete";
import { BarreOnglets } from "../ui/BarreOnglets";

const departs = [
  { h: "09:30", j: "30 août", route: "Tana → Mahajanga", vehicule: "Volkswagen Crafter 2.5 TDI · 8932 TBA", places: "12/19", prix: "55 000", acompte: "16 500" },
  { h: "10:00", j: "30 août", route: "Tana → Toamasina", vehicule: "Mercedes-Benz Sprinter 313 CDI · 4521 TAB", places: "3/19", prix: "45 000", acompte: "13 500" },
  { h: "08:30", j: "31 août", route: "Tana → Morondava", vehicule: "Nissan Patrol GR 4x4 · 7762 TAD", places: "0/7", prix: "75 000", acompte: "22 500" },
  { h: "16:00", j: "31 août", route: "Tana → Fianarantsoa", vehicule: "Toyota HiAce Grand Cabin · 1124 TAH", places: "5/16", prix: "40 000", acompte: "12 000" },
  { h: "06:00", j: "2 sept.", route: "Tana → Toliara", vehicule: "Nissan Patrol GR 4x4 · 7762 TAD", places: "0/7", prix: "75 000", acompte: "22 500" },
];

export const Departs: React.FC<{ surligne?: number }> = ({ surligne }) => {
  return (
    <>
      <Entete titre="Départs" sousTitre="Taxi-brousse interurbain · Madagascar" role="Voyageur" />
      <div style={{ padding: "12px 14px", backgroundColor: "#ffffff", borderBottom: "1px solid #d6dcd7", fontSize: 14, color: "#6b7873" }}>
        Toutes les destinations
      </div>
      <div style={{ padding: "10px 14px 6px", fontFamily: "IBM Plex Mono, monospace", fontSize: 11, letterSpacing: "0.1em", color: "#6b7873" }}>
        5 DÉPARTS
      </div>
      <div style={{ margin: "0 10px", borderRadius: 8, border: "1px solid #d6dcd7", backgroundColor: "#ffffff", overflow: "hidden" }}>
        {departs.map((d, i) => (
          <div key={d.route} style={{ display: "flex", gap: 12, padding: 12, borderTop: i === 0 ? "none" : "1px solid #e7ebe6", backgroundColor: surligne === i ? "#dde9e4" : "#ffffff" }}>
            <div style={{ width: 52, flex: "none", fontFamily: "IBM Plex Mono, monospace" }}>
              <div style={{ fontSize: 17, fontWeight: 600 }}>{d.h}</div>
              <div style={{ fontSize: 10, color: "#6b7873" }}>{d.j}</div>
            </div>
            <div style={{ minWidth: 0, flex: 1 }}>
              <div style={{ fontSize: 15, fontWeight: 600 }}>{d.route}</div>
              <div style={{ fontSize: 11, color: "#6b7873", marginTop: 2 }}>{d.vehicule}</div>
              <div style={{ display: "flex", justifyContent: "space-between", alignItems: "baseline", marginTop: 8, fontFamily: "IBM Plex Mono, monospace" }}>
                <span style={{ fontSize: 12, color: "#6b7873" }}>{d.places}</span>
                <span style={{ fontSize: 15, fontWeight: 600 }}>{d.prix} Ar</span>
              </div>
              <div style={{ display: "flex", justifyContent: "space-between", alignItems: "baseline", marginTop: 6 }}>
                <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, color: "#8a6318" }}>acompte {d.acompte} Ar</span>
                <span style={{ fontSize: 12, fontWeight: 600, color: "#0e5b4a" }}>Choisir ma place →</span>
              </div>
            </div>
          </div>
        ))}
      </div>
      <BarreOnglets onglets={["Départs", "Billets", "Colis", "Compte"]} actif={0} />
    </>
  );
};
