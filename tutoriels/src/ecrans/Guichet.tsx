import { Barre } from "../ui/Barre";

const passagers = [
  { place: "01", nom: "Tahina Randria", tel: "+261 34 77 111 22", code: "TB-NTJR1I", etat: "À BORD", du: null },
  { place: "03", nom: "Faly Rasolofo", tel: "+261 34 99 000 11", code: "TB-ENZ3SG", etat: null, du: "28 000" },
  { place: "05", nom: "Hery Rakoto", tel: "+261 32 44 555 66", code: "TB-QW8P2M", etat: null, du: "28 000" },
];

export const Guichet: React.FC<{ ouverte: number }> = ({ ouverte }) => {
  return (
    <>
      <div style={{ padding: "14px 14px 12px", backgroundColor: "#ffffff", borderBottom: "1px solid #d6dcd7" }}>
        <div style={{ fontSize: 17, fontWeight: 600 }}>Guichet 17:00</div>
        <div style={{ fontSize: 12, color: "#6b7873" }}>Antananarivo → Fianarantsoa · Embarquement</div>
      </div>

      <div style={{ padding: "14px 14px 16px", backgroundColor: "#ffffff", borderBottom: "1px solid #d6dcd7" }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "baseline" }}>
          <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, letterSpacing: "0.1em", color: "#6b7873" }}>
            RESTE À ENCAISSER
          </span>
          <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 20, fontWeight: 600, color: "#8a6318" }}>
            56 000 Ar
          </span>
        </div>
        <div style={{ marginTop: 10 }}>
          <Barre part={58} gauche="1 à bord · 52 000 Ar" droite="2 attendus · 56 000 Ar" />
        </div>
      </div>

      <div style={{ margin: "10px 10px 0", height: 44, borderRadius: 5, backgroundColor: "#e7ebe6", display: "flex", alignItems: "center", padding: "0 12px", fontSize: 14, color: "#6b7873" }}>
        Place ou nom du passager…
      </div>

      <div style={{ margin: "10px 10px 0", borderRadius: 8, border: "1px solid #d6dcd7", backgroundColor: "#ffffff", overflow: "hidden" }}>
        {passagers.map((p, i) => (
          <div key={p.code} style={{ position: "relative", overflow: "hidden", borderTop: i === 0 ? "none" : "1px solid #e7ebe6" }}>
            {i === ouverte ? (
              <div style={{ position: "absolute", top: 0, right: 0, bottom: 0, width: 132, backgroundColor: "#0e5b4a", color: "#ffffff", display: "flex", alignItems: "center", justifyContent: "center", fontSize: 13, fontWeight: 600, textAlign: "center", lineHeight: 1.25 }}>
                Encaisser
                <br />
                28 000
              </div>
            ) : null}
            <div style={{ position: "relative", display: "flex", alignItems: "center", gap: 12, padding: 12, paddingRight: i === ouverte ? 144 : 12, backgroundColor: p.etat ? "#dde9e4" : "#ffffff" }}>
              <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 15, fontWeight: 600, width: 24 }}>{p.place}</span>
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontSize: 14, fontWeight: 600 }}>{p.nom}</div>
                <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, color: "#6b7873" }}>
                  {p.tel} · {p.code}
                </div>
              </div>
              {p.etat ? (
                <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.08em", color: "#0e5b4a" }}>
                  ● {p.etat}
                </span>
              ) : (
                <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 13, fontWeight: 600, color: "#8a6318" }}>
                  {p.du}
                </span>
              )}
            </div>
          </div>
        ))}
      </div>

      <div style={{ padding: "10px 14px 0", fontSize: 11, color: "#6b7873" }}>
        Glissez une ligne vers la gauche pour encaisser le solde et embarquer.
      </div>

      <div style={{ padding: "14px 14px 0", fontFamily: "IBM Plex Mono, monospace", fontSize: 11, letterSpacing: "0.1em", color: "#6b7873" }}>
        COLIS À BORD · 1
      </div>
      <div style={{ margin: "8px 10px 0", borderRadius: 8, border: "1px solid #d6dcd7", backgroundColor: "#ffffff", padding: 12 }}>
        <div style={{ display: "flex", justifyContent: "space-between", gap: 8 }}>
          <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 12, fontWeight: 600 }}>COLIS-TANA-FIAN-003</span>
          <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.08em", color: "#0e5b4a", backgroundColor: "#dde9e4", borderRadius: 4, padding: "3px 6px" }}>EN ROUTE</span>
        </div>
        <div style={{ fontSize: 13, marginTop: 6 }}>Voahirana R. → Rivo Andriamanantena</div>
        <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, color: "#6b7873", marginTop: 2 }}>12 kg · 35 000 Ar</div>
      </div>

      <div style={{ marginTop: "auto", display: "flex", justifyContent: "space-between", alignItems: "baseline", padding: "14px 14px 18px", backgroundColor: "#ffffff", borderTop: "1px solid #d6dcd7" }}>
        <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, letterSpacing: "0.1em", color: "#6b7873" }}>
          TOTAL RESTANT · 2 PASSAGERS
        </span>
        <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 17, fontWeight: 600, color: "#8a6318" }}>
          56 000 Ar
        </span>
      </div>
    </>
  );
};
