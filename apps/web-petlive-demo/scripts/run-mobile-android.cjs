const { execFileSync, spawnSync } = require('node:child_process');
const { existsSync, realpathSync } = require('node:fs');
const { dirname, resolve } = require('node:path');

function getJavaVersion(javaPath) {
  const result = spawnSync(javaPath, ['-version'], { encoding: 'utf8' });
  const output = `${result.stdout ?? ''}\n${result.stderr ?? ''}`;
  const match = output.match(/version "(\d+)/);
  return match ? Number(match[1]) : null;
}

function findJavaOnPath() {
  const command = process.platform === 'win32' ? 'where.exe' : 'which';
  const output = execFileSync(command, ['java'], { encoding: 'utf8' });
  const javaPath = output.split(/\r?\n/).map((line) => line.trim()).find(Boolean);
  return javaPath ? realpathSync(javaPath) : null;
}

function javaHomeFromExecutable(javaPath) {
  return resolve(dirname(javaPath), '..');
}

function configureJava21() {
  const configuredHome = process.env.JAVA_HOME;
  const configuredJava = configuredHome
    ? resolve(configuredHome, 'bin', process.platform === 'win32' ? 'java.exe' : 'java')
    : null;

  if (configuredJava && existsSync(configuredJava) && getJavaVersion(configuredJava) === 21) {
    return configuredHome;
  }

  let pathJava;
  try {
    pathJava = findJavaOnPath();
  } catch {
    pathJava = null;
  }

  if (pathJava && getJavaVersion(pathJava) === 21) {
    const detectedHome = javaHomeFromExecutable(pathJava);
    process.env.JAVA_HOME = detectedHome;
    console.log(`Using JDK 21 from PATH: ${detectedHome}`);
    return detectedHome;
  }

  console.error(
    'Capacitor 8 requires JDK 21. Set JAVA_HOME to a JDK 21 installation and retry.',
  );
  process.exit(1);
}

function run(command, args) {
  const executable = process.platform === 'win32' && (command === 'npm' || command === 'npx')
    ? `${command}.cmd`
    : command;
  const result = spawnSync(executable, args, {
    env: process.env,
    shell: process.platform === 'win32',
    stdio: 'inherit',
  });
  if (result.error) console.error(result.error.message);
  return result.status ?? 1;
}

configureJava21();
const buildStatus = run('npm', ['run', 'mobile:build']);
if (buildStatus !== 0) process.exit(buildStatus);
process.exit(run('npx', ['cap', 'run', 'android', ...process.argv.slice(2)]));
