import { Entete } from "../ui/Entete";
import { BarreOnglets } from "../ui/BarreOnglets";
import { Barre } from "../ui/Barre";

export const Journee: React.FC<{ montant: string }> = ({ montant }) => {
  return (
    <>
      <Entete titre="Aujourd’hui" sousTitre="7 départs · 30 août" role="Chef de gare" />
      <div style={{ padding: "14px 14px 16px", backgroundColor: "#ffffff", borderBottom: "1px solid #d6dcd7" }}>
        <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, letterSpacing: "0.1em", color: "#6b7873" }}>
          ENCAISSÉ À CE JOUR
        </div>
        <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 34, fontWeight: 600, lineHeight: 1.15, marginTop: 4 }}>
          {montant}
        </div>
        <div style={{ marginTop: 12 }}>
          <Barre part={42} gauche="Rentré · 454 500 Ar" droite="Attendu au guichet · 640 500 Ar" />
        </div>
      </div>

      <div style={{ display: "flex", borderBottom: "1px solid #d6dcd7", backgroundColor: "#ffffff" }}>
        <div style={{ flex: 1, padding: "12px 14px" }}>
          <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.08em", color: "#6b7873" }}>
            PASSAGERS
          </div>
          <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 22, fontWeight: 600, marginTop: 4 }}>
            21 <span style={{ fontSize: 13, fontWeight: 400, color: "#6b7873" }}>/ 4 à bord</span>
          </div>
          <div style={{ fontSize: 11, color: "#6b7873" }}>17 attendus au guichet</div>
        </div>
        <div style={{ flex: 1, padding: "12px 14px", borderLeft: "1px solid #e7ebe6" }}>
          <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.08em", color: "#6b7873" }}>
            COLIS
          </div>
          <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 22, fontWeight: 600, marginTop: 4 }}>3</div>
          <div style={{ fontSize: 11, color: "#6b7873" }}>3 en circulation</div>
        </div>
      </div>

      <div style={{ padding: "12px 14px 6px", display: "flex", justifyContent: "space-between", alignItems: "baseline" }}>
        <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, letterSpacing: "0.1em", color: "#6b7873" }}>
          PROCHAINS DÉPARTS
        </span>
        <span style={{ fontSize: 12, fontWeight: 600, color: "#0e5b4a" }}>Tout voir</span>
      </div>

      <div style={{ margin: "0 10px", borderRadius: 8, border: "1px solid #d6dcd7", backgroundColor: "#ffffff", overflow: "hidden" }}>
        <div style={{ padding: 12 }}>
          <div style={{ display: "flex", gap: 12 }}>
            <div style={{ width: 52, flex: "none", fontFamily: "IBM Plex Mono, monospace" }}>
              <div style={{ fontSize: 17, fontWeight: 600 }}>17:00</div>
            </div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <div style={{ display: "flex", justifyContent: "space-between", gap: 8 }}>
                <span style={{ fontSize: 15, fontWeight: 600 }}>Tana → Fianarantsoa</span>
                <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.08em", color: "#0e5b4a", backgroundColor: "#dde9e4", borderRadius: 4, padding: "3px 6px", flex: "none" }}>
                  EMBARQUE
                </span>
              </div>
              <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, color: "#6b7873", marginTop: 2 }}>
                Toyota HiAce Grand Cabin · 1124 TAH
              </div>
              <div style={{ marginTop: 10, height: 40, borderRadius: 5, backgroundColor: "#0e5b4a", color: "#ffffff", display: "flex", alignItems: "center", justifyContent: "center", fontSize: 14, fontWeight: 600 }}>
                Ouvrir le guichet
              </div>
            </div>
          </div>
        </div>
      </div>
      <BarreOnglets onglets={["Journée", "Départs", "Colis", "Programmer"]} actif={0} />
    </>
  );
};
