import {AbsoluteFill, Audio, Easing, interpolate, staticFile, useCurrentFrame, useVideoConfig} from 'remotion';
import captions from '../public/captions.json';

const FONT = "'Noto Sans Thai', 'Loma', sans-serif"; // installed system fonts (no network needed)

const Captions = () => {
	const frame = useCurrentFrame();
	const {fps} = useVideoConfig();
	const t = frame / fps;
	const cur = captions.find((c) => t >= c.start && t < c.end);
	if (!cur) return null;
	const opacity = interpolate(t, [cur.start, cur.start + 0.15], [0, 1], {extrapolateRight: 'clamp'});
	return (
		<div style={{position: 'absolute', bottom: 150, left: 40, right: 40, textAlign: 'center', fontFamily: FONT, fontSize: 56, fontWeight: 700, color: '#fff', background: 'rgba(0,0,0,0.6)', padding: '16px 24px', borderRadius: 20, opacity}}>
			{cur.text}
		</div>
	);
};

export const Smoke = () => {
	const frame = useCurrentFrame();
	const {durationInFrames} = useVideoConfig();
	// Ball travels midfield -> penalty area along a curve
	const p = interpolate(frame, [0, durationInFrames - 15], [0, 1], {extrapolateRight: 'clamp', easing: Easing.inOut(Easing.quad)});
	const x = 150 + 420 * p;
	const y = 1000 - 620 * p - Math.sin(p * Math.PI) * 120;
	return (
		<AbsoluteFill style={{background: '#14532d', fontFamily: FONT}}>
			<Audio src={staticFile('voice.mp3')} />
			<svg width={720} height={1280} style={{position: 'absolute'}}>
				<g stroke="#fff" strokeWidth={4} fill="none" opacity={0.85}>
					<rect x={60} y={200} width={600} height={900} />
					<line x1={60} y1={650} x2={660} y2={650} />
					<circle cx={360} cy={650} r={90} />
					<rect x={190} y={200} width={340} height={160} />
					<rect x={190} y={940} width={340} height={160} />
				</g>
				<circle cx={x} cy={y} r={22} fill="#fff" stroke="#111" strokeWidth={4} />
			</svg>
			<div style={{position: 'absolute', top: 80, width: '100%', textAlign: 'center', color: '#fff', fontSize: 60, fontWeight: 700}}>
				ทดสอบฟุตบอลไทย
			</div>
			<Captions />
		</AbsoluteFill>
	);
};
