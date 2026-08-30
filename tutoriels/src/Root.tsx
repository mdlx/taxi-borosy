import "./index.css";
import "./polices";
import { Composition, Folder } from "remotion";

import { TutoVoyageur } from "./TutoVoyageur";
import { TutoProprietaire } from "./TutoProprietaire";
import { TutoChefDeGare } from "./TutoChefDeGare";

import { Ouverture as OuvertureVoyageur } from "./voyageur/Ouverture";
import { Etape1 as VoyageurEtape1 } from "./voyageur/Etape1";
import { Etape2 as VoyageurEtape2 } from "./voyageur/Etape2";
import { Etape3 as VoyageurEtape3 } from "./voyageur/Etape3";
import { Etape4 as VoyageurEtape4 } from "./voyageur/Etape4";

import { Etape1 as ProprioEtape1 } from "./proprietaire/Etape1";
import { Etape2 as ProprioEtape2 } from "./proprietaire/Etape2";
import { Etape3 as ProprioEtape3 } from "./proprietaire/Etape3";
import { Etape4 as ProprioEtape4 } from "./proprietaire/Etape4";

import { Etape1 as GareEtape1 } from "./chefdegare/Etape1";
import { Etape2 as GareEtape2 } from "./chefdegare/Etape2";
import { Etape3 as GareEtape3 } from "./chefdegare/Etape3";
import { Etape4 as GareEtape4 } from "./chefdegare/Etape4";

export const RemotionRoot: React.FC = () => {
  return (
    <>
      <Composition id="TutoVoyageur" component={TutoVoyageur} durationInFrames={745} fps={30} width={1920} height={1080} />
      <Composition id="TutoProprietaire" component={TutoProprietaire} durationInFrames={745} fps={30} width={1920} height={1080} />
      <Composition id="TutoChefDeGare" component={TutoChefDeGare} durationInFrames={745} fps={30} width={1920} height={1080} />

      <Folder name="Voyageur">
        <Composition id="Voyageur-Ouverture" component={OuvertureVoyageur} durationInFrames={105} fps={30} width={1920} height={1080} />
        <Composition id="Voyageur-Etape1" component={VoyageurEtape1} durationInFrames={150} fps={30} width={1920} height={1080} />
        <Composition id="Voyageur-Etape2" component={VoyageurEtape2} durationInFrames={150} fps={30} width={1920} height={1080} />
        <Composition id="Voyageur-Etape3" component={VoyageurEtape3} durationInFrames={150} fps={30} width={1920} height={1080} />
        <Composition id="Voyageur-Etape4" component={VoyageurEtape4} durationInFrames={150} fps={30} width={1920} height={1080} />
      </Folder>

      <Folder name="Proprietaire">
        <Composition id="Proprio-Etape1" component={ProprioEtape1} durationInFrames={150} fps={30} width={1920} height={1080} />
        <Composition id="Proprio-Etape2" component={ProprioEtape2} durationInFrames={150} fps={30} width={1920} height={1080} />
        <Composition id="Proprio-Etape3" component={ProprioEtape3} durationInFrames={150} fps={30} width={1920} height={1080} />
        <Composition id="Proprio-Etape4" component={ProprioEtape4} durationInFrames={150} fps={30} width={1920} height={1080} />
      </Folder>

      <Folder name="ChefDeGare">
        <Composition id="Gare-Etape1" component={GareEtape1} durationInFrames={150} fps={30} width={1920} height={1080} />
        <Composition id="Gare-Etape2" component={GareEtape2} durationInFrames={150} fps={30} width={1920} height={1080} />
        <Composition id="Gare-Etape3" component={GareEtape3} durationInFrames={150} fps={30} width={1920} height={1080} />
        <Composition id="Gare-Etape4" component={GareEtape4} durationInFrames={150} fps={30} width={1920} height={1080} />
      </Folder>
    </>
  );
};
