import { linearTiming, TransitionSeries } from "@remotion/transitions";
import { fade } from "@remotion/transitions/fade";
import { Ouverture } from "./voyageur/Ouverture";
import { Etape1 } from "./voyageur/Etape1";
import { Etape2 } from "./voyageur/Etape2";
import { Etape3 } from "./voyageur/Etape3";
import { Etape4 } from "./voyageur/Etape4";
import { Fin } from "./voyageur/Fin";

export const TutoVoyageur: React.FC = () => {
  return (
    <TransitionSeries>
      <TransitionSeries.Sequence durationInFrames={105} name="Ouverture">
        <Ouverture />
      </TransitionSeries.Sequence>
      <TransitionSeries.Transition presentation={fade()} timing={linearTiming({ durationInFrames: 12 })} />
      <TransitionSeries.Sequence durationInFrames={150} name="Étape 1">
        <Etape1 />
      </TransitionSeries.Sequence>
      <TransitionSeries.Transition presentation={fade()} timing={linearTiming({ durationInFrames: 12 })} />
      <TransitionSeries.Sequence durationInFrames={150} name="Étape 2">
        <Etape2 />
      </TransitionSeries.Sequence>
      <TransitionSeries.Transition presentation={fade()} timing={linearTiming({ durationInFrames: 12 })} />
      <TransitionSeries.Sequence durationInFrames={150} name="Étape 3">
        <Etape3 />
      </TransitionSeries.Sequence>
      <TransitionSeries.Transition presentation={fade()} timing={linearTiming({ durationInFrames: 12 })} />
      <TransitionSeries.Sequence durationInFrames={150} name="Étape 4">
        <Etape4 />
      </TransitionSeries.Sequence>
      <TransitionSeries.Transition presentation={fade()} timing={linearTiming({ durationInFrames: 12 })} />
      <TransitionSeries.Sequence durationInFrames={100} name="Fin">
        <Fin />
      </TransitionSeries.Sequence>
    </TransitionSeries>
  );
};
