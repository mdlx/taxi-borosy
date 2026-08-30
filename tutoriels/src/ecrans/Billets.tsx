import { Entete } from "../ui/Entete";
import { BarreOnglets } from "../ui/BarreOnglets";
import { Barre } from "../ui/Barre";

// Un QR stylisé : la trame exacte n'a pas d'importance ici, sa présence si.
const Qr: React.FC = () => {
  const cases = [] as boolean[];
  let graine = 7;
  for (let i = 0; i < 121; i++) {
    graine = (graine * 1103515245 + 12345) % 2147483648;
    cases.push(graine % 100 > 46);
  }
  return (
    <div style={{ display: "grid", gridTemplateColumns: "repeat(11, 6px)", gridTemplateRows: "repeat(11, 6px)", padding: 5, backgroundColor: "#ffffff", borderRadius: 4 }}>
      {cases.map((plein, i) => (
        <div key={i} style={{ backgroundColor: plein ? "#101a17" : "#ffffff" }} />
      ))}
    </div>
  );
};

const billets = [
  { code: "TB-LYXGSX", place: "12", route: "Tana → Mahajanga", quand: "30 août, 09:30", etat: "À EMBARQUER" },
  { code: "TB-AURAP1", place: "13", route: "Tana → Mahajanga", quand: "30 août, 09:30", etat: "À EMBARQUER" },
];

export const Billets: React.FC = () => {
  return (
    <>
      <Entete titre="Mes billets" sousTitre="2 à venir sur 2" role="Voyageur" />
      <div style={{ padding: 10, display: "flex", flexDirection: "column", gap: 10 }}>
        {billets.map((b) => (
          <div key={b.code} style={{ borderRadius: 8, border: "1px solid #d6dcd7", backgroundColor: "#ffffff", overflow: "hidden" }}>
            <div style={{ display: "flex", gap: 12, padding: 12 }}>
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.08em", color: "#0e5b4a", backgroundColor: "#dde9e4", borderRadius: 4, padding: "3px 6px", display: "inline-block" }}>
                  {b.etat}
                </div>
                <div style={{ fontSize: 15, fontWeight: 600, marginTop: 8 }}>{b.route}</div>
                <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, color: "#6b7873", marginTop: 2 }}>
                  {b.quand} · place {b.place}
                </div>
                <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 12, marginTop: 8 }}>{b.code}</div>
              </div>
              <Qr />
            </div>
            <div style={{ padding: "10px 12px 12px", borderTop: "1px dashed #b9c3bd" }}>
              <Barre part={30} gauche="Acompte réglé · 16 500 Ar" droite="À la gare · 38 500 Ar" />
            </div>
          </div>
        ))}
      </div>
      <BarreOnglets onglets={["Départs", "Billets", "Colis", "Compte"]} actif={1} />
    </>
  );
};
