import { Barre } from "../ui/Barre";

export const Paiement: React.FC<{ operateur: string }> = ({ operateur }) => {
  return (
    <>
      <div style={{ padding: "14px 14px 12px", backgroundColor: "#ffffff", borderBottom: "1px solid #d6dcd7" }}>
        <div style={{ fontSize: 17, fontWeight: 600 }}>Payer l’acompte</div>
        <div style={{ fontSize: 12, color: "#6b7873" }}>Places 12, 13 · Antananarivo → Mahajanga</div>
      </div>

      <div style={{ padding: "18px 14px 0", textAlign: "center" }}>
        <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, letterSpacing: "0.1em", color: "#6b7873" }}>
          À PAYER MAINTENANT
        </div>
        <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 40, fontWeight: 600, lineHeight: 1.1, marginTop: 4 }}>
          33 000
        </div>
        <div style={{ fontSize: 12, color: "#6b7873", marginTop: 4 }}>
          ariary · 30 % de 2 billets à 55 000 Ar
        </div>
      </div>

      <div style={{ padding: "16px 14px 0" }}>
        <Barre part={30} gauche="Maintenant · 33 000 Ar" droite="Solde à la gare · 77 000 Ar" />
      </div>

      <div style={{ padding: "18px 14px 0" }}>
        <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, letterSpacing: "0.1em", color: "#6b7873", marginBottom: 6 }}>
          DÉBITER L’ACOMPTE DEPUIS
        </div>
        <div style={{ borderRadius: 8, border: "1px solid #d6dcd7", overflow: "hidden", backgroundColor: "#ffffff" }}>
          {[
            { nom: "MVola", op: "Telma" },
            { nom: "Orange Money", op: "Orange Madagascar" },
            { nom: "Airtel Money", op: "Airtel Madagascar" },
          ].map((o, i) => (
            <div key={o.nom} style={{ display: "flex", alignItems: "center", gap: 12, padding: 12, borderTop: i === 0 ? "none" : "1px solid #e7ebe6", backgroundColor: o.nom === operateur ? "#dde9e4" : "#ffffff" }}>
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontSize: 14, fontWeight: 600 }}>{o.nom}</div>
                <div style={{ fontSize: 11, color: "#6b7873" }}>{o.op}</div>
              </div>
              {o.nom === operateur ? (
                <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.08em", color: "#0e5b4a", backgroundColor: "#ffffff", borderRadius: 4, padding: "4px 7px" }}>
                  CHOISI
                </div>
              ) : null}
            </div>
          ))}
        </div>
      </div>

      <div style={{ marginTop: "auto", padding: "12px 14px 16px", backgroundColor: "#ffffff", borderTop: "1px solid #d6dcd7" }}>
        <div style={{ height: 48, borderRadius: 5, backgroundColor: "#0e5b4a", color: "#ffffff", display: "flex", alignItems: "center", justifyContent: "center", fontSize: 15, fontWeight: 600 }}>
          Payer 33 000 Ar par {operateur}
        </div>
        <div style={{ marginTop: 8, textAlign: "center", fontSize: 11, color: "#6b7873" }}>
          Confirmation à valider sur +261 34 99 000 11.
        </div>
      </div>
    </>
  );
};
