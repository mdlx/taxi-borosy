// L'écran de l'application, à sa taille réelle de 390 × 800, dans une coque.
export const Telephone: React.FC<{ children: React.ReactNode }> = ({
  children,
}) => {
  return (
    <div
      style={{
        width: 418,
        height: 908,
        padding: 14,
        borderRadius: 46,
        backgroundColor: "#1a2521",
        boxShadow: "0 60px 120px -40px rgba(0,0,0,0.9)",
      }}
    >
      <div
        style={{
          width: 390,
          height: 880,
          borderRadius: 34,
          overflow: "hidden",
          backgroundColor: "#f1f3ef",
          display: "flex",
          flexDirection: "column",
          fontFamily: "Archivo, sans-serif",
          color: "#101a17",
        }}
      >
        {children}
      </div>
    </div>
  );
};
