import {Composition} from 'remotion';
import {Smoke} from './Smoke';

export const Root = () => (
	<Composition id="Smoke" component={Smoke} durationInFrames={150} fps={30} width={720} height={1280} />
);
