// La barre d'onglets du bas, avec l'onglet actif en vetiver.
export const BarreOnglets: React.FC<{ onglets: string[]; actif: number }> = ({
  onglets,
  actif,
}) => {
  return (
    <div
      style={{
        marginTop: "auto",
        display: "flex",
        borderTop: "1px solid #d6dcd7",
        backgroundColor: "#ffffff",
        padding: "10px 0 14px",
      }}
    >
      {onglets.map((onglet, i) => (
        <div
          key={onglet}
          style={{
            flex: 1,
            textAlign: "center",
            fontSize: 11,
            fontWeight: i === actif ? 600 : 400,
            color: i === actif ? "#0e5b4a" : "#6b7873",
          }}
        >
          <div
            style={{
              width: 18,
              height: 18,
              margin: "0 auto 4px",
              borderRadius: 4,
              backgroundColor: i === actif ? "#0e5b4a" : "#b9c3bd",
            }}
          />
          {onglet}
        </div>
      ))}
    </div>
  );
};
