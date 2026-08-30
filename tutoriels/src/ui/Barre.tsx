// La barre 30/70 : acompte réglé en plein, solde dû en hachures ocre.
export const Barre: React.FC<{
  part: number;
  gauche: string;
  droite: string;
}> = ({ part, gauche, droite }) => {
  return (
    <div>
      <div
        style={{
          display: "flex",
          height: 10,
          borderRadius: 5,
          overflow: "hidden",
          backgroundColor: "#e7ebe6",
        }}
      >
        <div style={{ width: part + "%", backgroundColor: "#0e5b4a" }} />
        <div
          style={{
            width: 100 - part + "%",
            backgroundImage:
              "repeating-linear-gradient(-45deg, #efe6d2 0 5px, transparent 5px 10px)",
          }}
        />
      </div>
      <div
        style={{
          display: "flex",
          justifyContent: "space-between",
          marginTop: 6,
          fontFamily: "IBM Plex Mono, monospace",
          fontSize: 11,
        }}
      >
        <span style={{ color: "#0e5b4a" }}>{gauche}</span>
        <span style={{ color: "#8a6318" }}>{droite}</span>
      </div>
    </div>
  );
};
