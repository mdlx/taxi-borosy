export const Programmer: React.FC<{ conflit: boolean }> = ({ conflit }) => {
  return (
    <>
      <div style={{ padding: "14px 14px 12px", backgroundColor: "#ffffff", borderBottom: "1px solid #d6dcd7" }}>
        <div style={{ fontSize: 17, fontWeight: 600 }}>Programmer un départ</div>
      </div>

      <div style={{ padding: "14px 14px 0", display: "flex", flexDirection: "column", gap: 14 }}>
        <div>
          <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.1em", color: "#6b7873", marginBottom: 6 }}>
            VÉHICULE
          </div>
          <div style={{ height: 44, borderRadius: 5, border: "1px solid #b9c3bd", backgroundColor: "#ffffff", display: "flex", alignItems: "center", padding: "0 12px", fontSize: 14 }}>
            Nissan Patrol GR 4x4 · 7762 TAD · 7 places
          </div>
          {conflit ? (
            <div style={{ fontSize: 11, color: "#9c3526", marginTop: 6 }}>
              Déjà engagé : Antananarivo → Morondava, 31 août, 08:30.
            </div>
          ) : null}
        </div>

        <div style={{ display: "flex", gap: 10 }}>
          {[
            { l: "DÉPART", v: "Antananarivo" },
            { l: "ARRIVÉE", v: "Toliara" },
          ].map((c) => (
            <div key={c.l} style={{ flex: 1, minWidth: 0 }}>
              <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.1em", color: "#6b7873", marginBottom: 6 }}>
                {c.l}
              </div>
              <div style={{ height: 44, borderRadius: 5, border: "1px solid #b9c3bd", backgroundColor: "#ffffff", display: "flex", alignItems: "center", padding: "0 12px", fontSize: 14 }}>
                {c.v}
              </div>
            </div>
          ))}
        </div>

        <div>
          <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.1em", color: "#6b7873", marginBottom: 6 }}>
            DATE ET HEURE DE DÉPART
          </div>
          <div style={{ height: 44, borderRadius: 5, border: "1px solid #b9c3bd", backgroundColor: "#ffffff", display: "flex", alignItems: "center", padding: "0 12px", fontFamily: "IBM Plex Mono, monospace", fontSize: 14 }}>
            {conflit ? "31/08/2026, 09:00" : "02/09/2026, 06:00"}
          </div>
        </div>

        <div style={{ display: "flex", gap: 10 }}>
          <div style={{ flex: 1 }}>
            <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.1em", color: "#6b7873", marginBottom: 6 }}>
              DURÉE ESTIMÉE (H)
            </div>
            <div style={{ height: 44, borderRadius: 5, border: "1px solid #b9c3bd", backgroundColor: "#ffffff", display: "flex", alignItems: "center", padding: "0 12px", fontFamily: "IBM Plex Mono, monospace", fontSize: 14 }}>
              6
            </div>
            <div style={{ fontSize: 11, color: "#6b7873", marginTop: 4 }}>
              {conflit ? "Arrivée vers 31 août, 15:00" : "Arrivée vers 2 sept., 12:00"}
            </div>
          </div>
          <div style={{ width: 96, flex: "none" }}>
            <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.1em", color: "#6b7873", marginBottom: 6 }}>
              QUAI
            </div>
            <div style={{ height: 44, borderRadius: 5, border: "1px solid #b9c3bd", backgroundColor: "#ffffff", display: "flex", alignItems: "center", padding: "0 12px", fontFamily: "IBM Plex Mono, monospace", fontSize: 14 }}>
              B1
            </div>
          </div>
        </div>

        <div>
          <div style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 10, letterSpacing: "0.1em", color: "#6b7873", marginBottom: 6 }}>
            TARIF PAR PLACE (AR)
          </div>
          <div style={{ height: 44, borderRadius: 5, border: "1px solid #b9c3bd", backgroundColor: "#ffffff", display: "flex", alignItems: "center", padding: "0 12px", fontFamily: "IBM Plex Mono, monospace", fontSize: 15 }}>
            75000
          </div>
        </div>
      </div>

      <div style={{ marginTop: "auto", padding: "12px 14px 16px", backgroundColor: "#ffffff", borderTop: "1px solid #d6dcd7" }}>
        <div style={{ height: 48, borderRadius: 5, backgroundColor: "#0e5b4a", color: "#ffffff", display: "flex", alignItems: "center", justifyContent: "center", fontSize: 15, fontWeight: 600 }}>
          Programmer le départ
        </div>
      </div>
    </>
  );
};
