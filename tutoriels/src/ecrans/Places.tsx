import { Barre } from "../ui/Barre";

const occupees = ["1", "2", "3", "4", "6", "7", "8", "9", "10", "11"];

export const Places: React.FC<{ choisies: string[] }> = ({ choisies }) => {
  return (
    <>
      <div style={{ padding: "14px 14px 12px", backgroundColor: "#ffffff", borderBottom: "1px solid #d6dcd7" }}>
        <div style={{ fontSize: 17, fontWeight: 600 }}>Choisir vos places</div>
        <div style={{ fontSize: 12, color: "#6b7873" }}>Antananarivo → Mahajanga · 30 août, 09:30</div>
      </div>

      <div style={{ display: "flex", justifyContent: "space-between", alignItems: "baseline", padding: "12px 14px 8px" }}>
        <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, letterSpacing: "0.1em", color: "#6b7873" }}>
          TOUCHEZ LES PLACES À RÉSERVER
        </span>
        <span style={{ fontSize: 11, color: "#6b7873" }}>Sprinter · 19 places</span>
      </div>

      <div style={{ display: "flex", flexDirection: "column", alignItems: "center", gap: 8, padding: "6px 0" }}>
        {[0, 1, 2, 3, 4].map((rangee) => (
          <div key={rangee} style={{ display: "grid", gridTemplateColumns: "repeat(4, 44px)", gap: 8 }}>
            {[0, 1, 2, 3].map((colonne) => {
              const numero = rangee === 0 ? (colonne === 0 ? null : String(colonne)) : String(rangee * 4 + colonne);
              if (numero === null) {
                return (
                  <div key={colonne} style={{ width: 44, height: 44, borderRadius: 5, backgroundColor: "#101a17" }} />
                );
              }
              const prise = occupees.includes(numero);
              const choisie = choisies.includes(numero);
              return (
                <div
                  key={colonne}
                  style={{
                    width: 44,
                    height: 44,
                    borderRadius: 5,
                    border: choisie ? "1px solid #0e5b4a" : prise ? "1px dashed #b9c3bd" : "1px solid #b9c3bd",
                    backgroundColor: choisie ? "#0e5b4a" : prise ? "#e7ebe6" : "#ffffff",
                    color: choisie ? "#ffffff" : prise ? "#6b7873" : "#3a4744",
                    display: "flex",
                    alignItems: "center",
                    justifyContent: "center",
                    fontFamily: "IBM Plex Mono, monospace",
                    fontSize: 14,
                    fontWeight: choisie ? 600 : 500,
                  }}
                >
                  {numero}
                </div>
              );
            })}
          </div>
        ))}
      </div>

      <div style={{ marginTop: "auto", padding: "12px 14px 16px", backgroundColor: "#ffffff", borderTop: "1px solid #d6dcd7" }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "baseline", marginBottom: 10 }}>
          <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 17, fontWeight: 600 }}>
            {choisies.length} place{choisies.length > 1 ? "s" : ""}
            <span style={{ marginLeft: 8, fontSize: 13, fontWeight: 400, color: "#6b7873" }}>
              n° {choisies.join(", ")}
            </span>
          </span>
          <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 14, fontWeight: 600 }}>
            {(55000 * choisies.length).toLocaleString("fr-FR")} Ar
          </span>
        </div>
        <Barre part={30} gauche={"Acompte 30 % · " + (16500 * choisies.length).toLocaleString("fr-FR") + " Ar"} droite={"À la gare · " + (38500 * choisies.length).toLocaleString("fr-FR") + " Ar"} />
        <div style={{ marginTop: 14, height: 48, borderRadius: 5, backgroundColor: "#0e5b4a", color: "#ffffff", display: "flex", alignItems: "center", justifyContent: "center", fontSize: 15, fontWeight: 600 }}>
          Continuer vers le paiement
        </div>
      </div>
    </>
  );
};
