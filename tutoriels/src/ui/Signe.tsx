// Le signe de Taxi-Borosy : une place vue de dessus. La couture de l'assise
// tombe à 30 %, comme l'acompte.
export const Signe: React.FC<{ taille: number; couleur: string }> = ({
  taille,
  couleur,
}) => {
  return (
    <svg width={taille} height={taille} viewBox="0 0 32 32" fill={couleur}>
      <rect x="8.5" y="3" width="15" height="5.6" rx="2.8" />
      <rect x="3" y="10.4" width="4.6" height="17.6" rx="2.3" />
      <rect x="24.4" y="10.4" width="4.6" height="17.6" rx="2.3" />
      <rect x="9.2" y="10.4" width="13.6" height="4.9" rx="2.4" />
      <rect x="9.2" y="16.5" width="13.6" height="11.5" rx="2.8" />
    </svg>
  );
};
