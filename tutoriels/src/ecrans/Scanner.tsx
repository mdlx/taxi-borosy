import { Barre } from "../ui/Barre";

export const Scanner: React.FC<{ etat: string }> = ({ etat }) => {
  if (etat === "viseur") {
    return (
      <div style={{ height: "100%", display: "flex", flexDirection: "column", backgroundColor: "#101a17" }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", padding: "14px 14px 12px" }}>
          <div>
            <div style={{ fontSize: 15, fontWeight: 600, color: "#ffffff" }}>Scanner un billet</div>
            <div style={{ fontSize: 11, color: "#b9c3bd" }}>Présentez le QR du billet devant la caméra</div>
          </div>
          <div style={{ padding: "8px 12px", borderRadius: 5, border: "1px solid rgba(255,255,255,0.28)", color: "#ffffff", fontSize: 13, fontWeight: 600 }}>
            Fermer
          </div>
        </div>
        <div style={{ flex: 1, position: "relative", backgroundColor: "#000000", display: "flex", alignItems: "center", justifyContent: "center" }}>
          <div style={{ width: 230, height: 230, position: "relative" }}>
            {[
              { top: 0, left: 0, borderTop: "3px solid #fff", borderLeft: "3px solid #fff" },
              { top: 0, right: 0, borderTop: "3px solid #fff", borderRight: "3px solid #fff" },
              { bottom: 0, left: 0, borderBottom: "3px solid #fff", borderLeft: "3px solid #fff" },
              { bottom: 0, right: 0, borderBottom: "3px solid #fff", borderRight: "3px solid #fff" },
            ].map((coin, i) => (
              <div key={i} style={{ position: "absolute", width: 30, height: 30, ...coin }} />
            ))}
          </div>
        </div>
        <div style={{ padding: "12px 14px 16px" }}>
          <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.1em", color: "#b9c3bd", marginBottom: 6 }}>
            OU SAISIR LE CODE DU BILLET
          </div>
          <div style={{ height: 44, borderRadius: 5, backgroundColor: "#ffffff", display: "flex", alignItems: "center", padding: "0 12px", fontFamily: "IBM Plex Mono, monospace", fontSize: 14, color: "#6b7873" }}>
            TB-XXXXXX
          </div>
        </div>
      </div>
    );
  }

  return (
    <div style={{ height: "100%", display: "flex", flexDirection: "column", backgroundColor: "#f1f3ef", padding: 16 }}>
      <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start", gap: 12 }}>
        <div style={{ minWidth: 0 }}>
          <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, letterSpacing: "0.1em", color: "#6b7873" }}>
            PLACE 12
          </div>
          <div style={{ fontSize: 19, fontWeight: 600, marginTop: 2 }}>Faly Rasolofo</div>
          <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, color: "#6b7873" }}>
            +261 34 99 000 11
          </div>
        </div>
        <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.08em", color: "#0e5b4a", backgroundColor: "#dde9e4", borderRadius: 4, padding: "4px 7px", flex: "none" }}>
          ● À EMBARQUER
        </span>
      </div>

      <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, color: "#6b7873", marginTop: 10 }}>
        TB-LYXGSX · Antananarivo → Mahajanga · 30 août, 09:30
      </div>

      <div style={{ marginTop: 14 }}>
        <Barre part={30} gauche="Acompte réglé · 16 500 Ar" droite="Reste au guichet · 38 500 Ar" />
      </div>

      <div style={{ marginTop: 18, height: 48, borderRadius: 5, backgroundColor: "#0e5b4a", color: "#ffffff", display: "flex", alignItems: "center", justifyContent: "center", fontSize: 15, fontWeight: 600 }}>
        Encaisser 38 500 Ar et embarquer
      </div>
      <div style={{ marginTop: 8, height: 44, borderRadius: 5, border: "1px solid #b9c3bd", backgroundColor: "#ffffff", display: "flex", alignItems: "center", justifyContent: "center", fontSize: 14, fontWeight: 600 }}>
        Ouvrir le guichet de ce départ
      </div>
    </div>
  );
};
