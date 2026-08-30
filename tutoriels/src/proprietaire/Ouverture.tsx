import { AbsoluteFill, Easing, Interactive, interpolate, useCurrentFrame, useVideoConfig } from "remotion";
import { Signe } from "../ui/Signe";

export const Ouverture: React.FC = () => {
  const { fps } = useVideoConfig();
  const frame = useCurrentFrame();

  return (
    <AbsoluteFill
      name="Ouverture"
      style={{
        backgroundColor: "#101a17",
        display: "flex",
        flexDirection: "column",
        justifyContent: "center",
        paddingLeft: 140,
        paddingRight: 140,
        fontFamily: "Archivo, sans-serif",
      }}
    >
      <Interactive.Div
        name="Signe"
        style={{
          opacity: interpolate(frame, [0, 0.6 * fps], [0, 1], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
            easing: Easing.bezier(0.16, 1, 0.3, 1),
          }),
          scale: interpolate(frame, [0, 0.9 * fps], [0.7, 1], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
            easing: Easing.bezier(0.16, 1, 0.3, 1),
            output: "perceptual-scale",
          }),
          marginBottom: 44,
        }}
      >
        <Signe taille={92} couleur="#63b399" />
      </Interactive.Div>

      <Interactive.Div
        name="Rôle"
        style={{
          opacity: interpolate(frame, [0.3 * fps, 1 * fps], [0, 1], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
            easing: Easing.bezier(0.16, 1, 0.3, 1),
          }),
          fontFamily: "IBM Plex Mono, monospace",
          fontSize: 30,
          letterSpacing: "0.16em",
          textTransform: "uppercase",
          color: "#6b7873",
          marginBottom: 26,
        }}
      >
        Propriétaire de véhicule
      </Interactive.Div>

      <Interactive.Div
        name="Titre"
        style={{
          opacity: interpolate(frame, [0.5 * fps, 1.3 * fps], [0, 1], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
            easing: Easing.bezier(0.16, 1, 0.3, 1),
          }),
          translate: interpolate(frame, [0.5 * fps, 1.5 * fps], ["0px 26px", "0px 0px"], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
            easing: Easing.bezier(0.16, 1, 0.3, 1),
          }),
          fontSize: 116,
          fontWeight: 700,
          letterSpacing: "-0.025em",
          lineHeight: 1.02,
          color: "#ffffff",
          maxWidth: 1400,
        }}
      >
        Gérer sa flotte
      </Interactive.Div>

      <Interactive.Div
        name="Sous-titre"
        style={{
          opacity: interpolate(frame, [0.9 * fps, 1.7 * fps], [0, 1], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
            easing: Easing.bezier(0.16, 1, 0.3, 1),
          }),
          fontSize: 44,
          lineHeight: 1.4,
          color: "#b9c3bd",
          maxWidth: 1150,
          marginTop: 34,
        }}
      >
        Déclarer ses véhicules, dessiner leur cabine, suivre les départs et les recettes.
      </Interactive.Div>
    </AbsoluteFill>
  );
};
