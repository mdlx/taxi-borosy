export const PlanCabine: React.FC<{ horsService: string[] }> = ({ horsService }) => {
  const reference = (r: number, c: number) => String.fromCharCode(65 + r) + (c + 1);
  return (
    <>
      <div style={{ padding: "14px 14px 12px", backgroundColor: "#ffffff", borderBottom: "1px solid #d6dcd7" }}>
        <div style={{ fontSize: 17, fontWeight: 600 }}>Modifier le Coaster</div>
      </div>

      <div style={{ padding: "14px 14px 0" }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "baseline" }}>
          <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, letterSpacing: "0.1em", color: "#6b7873" }}>
            CONFIGURATION DES SIÈGES
          </span>
          <span style={{ fontFamily: "IBM Plex Mono, monospace", fontSize: 11, color: "#6b7873" }}>
            16 places vendables
          </span>
        </div>

        <div style={{ display: "flex", gap: 8, marginTop: 10 }}>
          {["7 places", "16 places", "19 places"].map((p) => (
            <div key={p} style={{ flex: 1, height: 38, borderRadius: 5, border: p === "16 places" ? "1px solid #0e5b4a" : "1px solid #b9c3bd", backgroundColor: p === "16 places" ? "#dde9e4" : "#ffffff", color: p === "16 places" ? "#0e5b4a" : "#3a4744", display: "flex", alignItems: "center", justifyContent: "center", fontSize: 13, fontWeight: 600 }}>
              {p}
            </div>
          ))}
        </div>

        <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", gap: 12, marginTop: 12, padding: "10px 12px", borderRadius: 5, border: "1px solid #d6dcd7", backgroundColor: "#ffffff" }}>
          <div>
            <div style={{ fontSize: 14, fontWeight: 500 }}>Couloir central</div>
            <div style={{ fontSize: 11, color: "#6b7873" }}>Places jointives sur toute la largeur</div>
          </div>
          <div style={{ width: 44, height: 26, borderRadius: 13, backgroundColor: "#d6dcd7", padding: 3, display: "flex" }}>
            <div style={{ width: 20, height: 20, borderRadius: 10, backgroundColor: "#ffffff" }} />
          </div>
        </div>

        <div style={{ fontSize: 11, color: "#6b7873", marginTop: 12 }}>
          Touchez une case pour changer son état : <b style={{ color: "#101a17" }}>vendable</b> →{" "}
          <b style={{ color: "#101a17" }}>hors service</b> → <b style={{ color: "#101a17" }}>absente</b>.
        </div>

        <div style={{ marginTop: 10, padding: 12, borderRadius: 8, border: "1px solid #d6dcd7", backgroundColor: "#ffffff", display: "flex", flexDirection: "column", alignItems: "center", gap: 8 }}>
          {[0, 1, 2, 3, 4].map((r) => (
            <div key={r} style={{ display: "grid", gridTemplateColumns: "repeat(4, 44px)", gap: 8 }}>
              {[0, 1, 2, 3].map((c) => {
                if (r === 0 && c === 0) {
                  return <div key={c} style={{ width: 44, height: 44, borderRadius: 5, backgroundColor: "#101a17" }} />;
                }
                const ref = reference(r, c);
                const absente = r === 4 && c > 0;
                const hs = horsService.includes(ref);
                return (
                  <div key={c} style={{ width: 44, height: 44, borderRadius: 5, border: absente ? "1px dashed #d6dcd7" : hs ? "1px dashed #b9c3bd" : "1px solid #b9c3bd", backgroundColor: absente ? "transparent" : hs ? "#e7ebe6" : "#ffffff", color: hs ? "#6b7873" : "#3a4744", display: "flex", alignItems: "center", justifyContent: "center", fontFamily: "IBM Plex Mono, monospace", fontSize: 12 }}>
                    {absente ? "+" : ref}
                  </div>
                );
              })}
            </div>
          ))}
        </div>
      </div>

      <div style={{ display: "flex", flexWrap: "wrap", gap: 12, padding: "12px 14px 0", fontSize: 11, color: "#6b7873" }}>
        {[
          { l: "Vendable", fond: "#ffffff", trait: "1px solid #b9c3bd" },
          { l: "Hors service", fond: "#e7ebe6", trait: "1px dashed #b9c3bd" },
          { l: "Absente", fond: "transparent", trait: "1px dashed #d6dcd7" },
        ].map((c) => (
          <span key={c.l} style={{ display: "flex", alignItems: "center", gap: 6 }}>
            <i style={{ display: "block", width: 13, height: 13, borderRadius: 3, backgroundColor: c.fond, border: c.trait }} />
            {c.l}
          </span>
        ))}
      </div>

      <div style={{ marginTop: "auto", display: "flex", gap: 8, padding: "12px 14px 16px", backgroundColor: "#ffffff", borderTop: "1px solid #d6dcd7" }}>
        <div style={{ flex: 1, height: 48, borderRadius: 5, border: "1px solid #b9c3bd", backgroundColor: "#ffffff", display: "flex", alignItems: "center", justifyContent: "center", fontSize: 15, fontWeight: 600 }}>
          Annuler
        </div>
        <div style={{ flex: 1, height: 48, borderRadius: 5, backgroundColor: "#0e5b4a", color: "#ffffff", display: "flex", alignItems: "center", justifyContent: "center", fontSize: 15, fontWeight: 600 }}>
          Enregistrer
        </div>
      </div>
    </>
  );
};
