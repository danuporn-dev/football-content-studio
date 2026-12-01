import {Config} from '@remotion/cli/config';
import {execSync} from 'node:child_process';

// Use the pre-installed Playwright Chromium (Remotion's own Chrome download host is blocked).
// Override with CHROME_EXECUTABLE if needed.
const detect = () =>
	process.env.CHROME_EXECUTABLE ??
	execSync(`node -e "console.log(require('playwright').chromium.executablePath())"`, {encoding: 'utf8'}).trim();

Config.setBrowserExecutable(detect());
Config.setChromiumOpenGlRenderer('swangle');
Config.setVideoImageFormat('png');
Config.setCodec('h264');
Config.setPixelFormat('yuv420p');
Config.setConcurrency(2);
