import { Entete } from "../ui/Entete";
import { BarreOnglets } from "../ui/BarreOnglets";
import { Barre } from "../ui/Barre";

const lignes = [
  { h: "09:30", j: "30 août", route: "Tana → Mahajanga", vehicule: "Crafter 2.5 TDI · 8932 TBA", places: "12/19", part: 36 },
  { h: "10:00", j: "30 août", route: "Tana → Toamasina", vehicule: "Sprinter 313 CDI · 4521 TAB", places: "3/19", part: 30 },
];

export const DepartsProprio: React.FC = () => {
  return (
    <>
      <Entete titre="Mes départs" sousTitre="2 programmés · 30 août" role="Propriétaire" />
      <div style={{ margin: 10, borderRadius: 8, border: "1px solid #d6dcd7", backgroundColor: "#ffffff", overflow: "hidden" }}>
        {lignes.map((l, i) => (
          <div key={l.route} style={{ padding: 12, borderTop: i === 0 ? "none" : "1px solid #e7ebe6" }}>
            <div style={{ display: "flex", gap: 12 }}>
              <div style={{ width: 52, flex: "none", fontFamily: "IBM Plex Mono, monospace" }}>
                <div style={{ fontSize: 17, fontWeight: 600 }}>{l.h}</div>
                <div style={{ fontSize: 10, color: "#6b7873" }}>{l.j}</div>
              </div>
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontSize: 15, fontWeight: 600 }}>{l.route}</div>
                <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, color: "#6b7873", marginTop: 2 }}>
                  {l.vehicule}
                </div>
                <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 12, color: "#6b7873", marginTop: 6 }}>
                  {l.places} vendues
                </div>
              </div>
            </div>
            <div style={{ marginTop: 10 }}>
              <Barre part={l.part} gauche="Acomptes rentrés" droite="Attendu au guichet" />
            </div>
          </div>
        ))}
      </div>
      <BarreOnglets onglets={["Flotte", "Départs", "Recettes"]} actif={1} />
    </>
  );
};
