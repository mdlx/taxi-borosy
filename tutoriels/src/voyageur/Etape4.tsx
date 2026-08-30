import { AbsoluteFill, Easing, Interactive, interpolate, useCurrentFrame, useVideoConfig } from "remotion";
import { Telephone } from "../ui/Telephone";
import { Billets } from "../ecrans/Billets";

export const Etape4: React.FC = () => {
  const { fps } = useVideoConfig();
  const frame = useCurrentFrame();

  return (
    <AbsoluteFill
      name="Etape4"
      style={{
        backgroundColor: "#101a17",
        display: "flex",
        flexDirection: "row",
        alignItems: "center",
        justifyContent: "space-between",
        paddingLeft: 140,
        paddingRight: 130,
        fontFamily: "Archivo, sans-serif",
      }}
    >
      <div style={{ width: 1020, flex: "none" }}>
        <Interactive.Div
          name="Numéro d’étape"
          style={{
            opacity: interpolate(frame, [0, 0.5 * fps], [0, 1], {
              extrapolateLeft: "clamp",
              extrapolateRight: "clamp",
              easing: Easing.bezier(0.16, 1, 0.3, 1),
            }),
            fontFamily: "IBM Plex Mono, monospace",
            fontSize: 28,
            letterSpacing: "0.16em",
            color: "#0e5b4a",
            marginBottom: 26,
          }}
        >
          ÉTAPE 4 SUR 4
        </Interactive.Div>

        <Interactive.Div
          name="Titre d’étape"
          style={{
            opacity: interpolate(frame, [0.15 * fps, 0.85 * fps], [0, 1], {
              extrapolateLeft: "clamp",
              extrapolateRight: "clamp",
              easing: Easing.bezier(0.16, 1, 0.3, 1),
            }),
            translate: interpolate(frame, [0.15 * fps, 1.1 * fps], ["0px 30px", "0px 0px"], {
              extrapolateLeft: "clamp",
              extrapolateRight: "clamp",
              easing: Easing.bezier(0.16, 1, 0.3, 1),
            }),
            fontSize: 88,
            fontWeight: 700,
            letterSpacing: "-0.022em",
            lineHeight: 1.05,
            color: "#ffffff",
          }}
        >
          Retrouver ses billets
        </Interactive.Div>

        <Interactive.Div
          name="Explication"
          style={{
            opacity: interpolate(frame, [0.5 * fps, 1.3 * fps], [0, 1], {
              extrapolateLeft: "clamp",
              extrapolateRight: "clamp",
              easing: Easing.bezier(0.16, 1, 0.3, 1),
            }),
            translate: interpolate(frame, [0.5 * fps, 1.4 * fps], ["0px 22px", "0px 0px"], {
              extrapolateLeft: "clamp",
              extrapolateRight: "clamp",
              easing: Easing.bezier(0.16, 1, 0.3, 1),
            }),
            fontSize: 44,
            lineHeight: 1.42,
            color: "#b9c3bd",
            marginTop: 34,
            maxWidth: 900,
          }}
        >
          Chaque billet porte son code et son QR. C'est ce que le chef de gare scanne à l'embarquement.
        </Interactive.Div>
      </div>

      <Interactive.Div
        name="Téléphone"
        style={{
          opacity: interpolate(frame, [0.2 * fps, 1 * fps], [0, 1], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
            easing: Easing.bezier(0.16, 1, 0.3, 1),
          }),
          translate: interpolate(frame, [0.2 * fps, 1.4 * fps], ["70px 0px", "0px 0px"], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
            easing: Easing.bezier(0.16, 1, 0.3, 1),
          }),
          flex: "none",
        }}
      >
        <Telephone>
          <Billets />
        </Telephone>
      </Interactive.Div>
    </AbsoluteFill>
  );
};
