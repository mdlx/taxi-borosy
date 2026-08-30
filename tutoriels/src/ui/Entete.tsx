// L'en-tête blanc de l'application, avec la pastille de rôle.
export const Entete: React.FC<{
  titre: string;
  sousTitre: string;
  role: string;
}> = ({ titre, sousTitre, role }) => {
  return (
    <div
      style={{
        display: "flex",
        alignItems: "center",
        justifyContent: "space-between",
        gap: 12,
        padding: "14px 14px 12px",
        backgroundColor: "#ffffff",
        borderBottom: "1px solid #d6dcd7",
      }}
    >
      <div style={{ minWidth: 0 }}>
        <div style={{ fontSize: 17, fontWeight: 600, lineHeight: 1.15 }}>
          {titre}
        </div>
        <div style={{ fontSize: 12, color: "#6b7873", lineHeight: 1.3 }}>
          {sousTitre}
        </div>
      </div>
      <div
        style={{
          flex: "none",
          display: "flex",
          alignItems: "center",
          gap: 6,
          padding: "7px 10px",
          borderRadius: 5,
          backgroundColor: "#e7ebe6",
          fontSize: 12,
          fontWeight: 600,
        }}
      >
        <span
          style={{
            width: 6,
            height: 6,
            borderRadius: 3,
            backgroundColor: "#0e5b4a",
          }}
        />
        {role}
      </div>
    </div>
  );
};
