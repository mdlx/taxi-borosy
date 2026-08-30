import { AbsoluteFill, Easing, Interactive, interpolate, useCurrentFrame, useVideoConfig } from "remotion";
import { Signe } from "../ui/Signe";

export const Fin: React.FC = () => {
  const { fps } = useVideoConfig();
  const frame = useCurrentFrame();

  return (
    <AbsoluteFill
      name="Fin"
      style={{
        backgroundColor: "#0e5b4a",
        display: "flex",
        flexDirection: "column",
        alignItems: "center",
        justifyContent: "center",
        fontFamily: "Archivo, sans-serif",
      }}
    >
      <Interactive.Div
        name="Signe final"
        style={{
          opacity: interpolate(frame, [0, 0.7 * fps], [0, 1], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
            easing: Easing.bezier(0.16, 1, 0.3, 1),
          }),
          marginBottom: 40,
        }}
      >
        <Signe taille={86} couleur="#ffffff" />
      </Interactive.Div>

      <Interactive.Div
        name="Phrase finale"
        style={{
          opacity: interpolate(frame, [0.4 * fps, 1.2 * fps], [0, 1], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
            easing: Easing.bezier(0.16, 1, 0.3, 1),
          }),
          fontSize: 76,
          fontWeight: 700,
          letterSpacing: "-0.02em",
          color: "#ffffff",
          textAlign: "center",
          maxWidth: 1400,
          lineHeight: 1.12,
        }}
      >
        Le solde se règle à la gare, le billet reste dans le téléphone.
      </Interactive.Div>
    </AbsoluteFill>
  );
};
