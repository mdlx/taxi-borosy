import { continueRender, delayRender, staticFile } from "remotion";

const attente = delayRender("Chargement des polices");

const archivo = new FontFace(
  "Archivo",
  `url(${staticFile("polices/archivo-variable.woff2")}) format("woff2-variations")`,
  { weight: "100 900" },
);

const monoNormal = new FontFace(
  "IBM Plex Mono",
  `url(${staticFile("polices/plex-mono-400.woff2")}) format("woff2")`,
  { weight: "400" },
);

const monoMoyen = new FontFace(
  "IBM Plex Mono",
  `url(${staticFile("polices/plex-mono-500.woff2")}) format("woff2")`,
  { weight: "500" },
);

Promise.all([archivo.load(), monoNormal.load(), monoMoyen.load()])
  .then((chargees) => {
    chargees.forEach((police) => document.fonts.add(police));
    continueRender(attente);
  })
  .catch(() => continueRender(attente));
