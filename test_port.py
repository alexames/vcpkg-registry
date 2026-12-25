'''Check that ports of this registry can be installed, as a user would.

Example:
  python test_port.py lua-z3

The committed state of the registry (HEAD) is tested, not the working tree.
Needs vcpkg, from --vcpkg, VCPKG_ROOT, VCPKG_INSTALLATION_ROOT or PATH.
'''
import argparse
import json
import os
import pathlib
import shutil
import subprocess
import sys
import tempfile

REGISTRY = pathlib.Path(__file__).resolve().parent

# Where the ports find dependencies that this registry does not have, like z3.
VCPKG_REPOSITORY = 'https://github.com/microsoft/vcpkg'
VCPKG_BASELINE = '75a2e14262fc23c1f03bac18e135c4866dd25b51'


def git(*args):
  return subprocess.run(['git', '-C', str(REGISTRY), *args], check=True,
                        capture_output=True, encoding='utf-8').stdout.strip()


def committedJson(path):
  return json.loads(git('show', f'HEAD:{path}'))


def versionOf(entry):
  for key in ('version', 'version-semver', 'version-string', 'version-date'):
    if key in entry:
      return entry[key], entry.get('port-version', 0)
  return None


def checkVersions(port, baselines):
  '''Return what is wrong with the version database entries of a port.'''
  version = versionOf(committedJson(f'ports/{port}/vcpkg.json'))
  baseline = baselines.get(port)
  if baseline is None:
    return [f'{port} is not in versions/baseline.json']
  errors = []
  if (baseline['baseline'], baseline.get('port-version', 0)) != version:
    errors.append(f'the baseline of {port} is not the version of the port')
  entries = committedJson(f'versions/{port[0]}-/{port}.json')['versions']
  trees = [e['git-tree'] for e in entries if versionOf(e) == version]
  if trees != [git('rev-parse', f'HEAD:ports/{port}')]:
    errors.append(f'the git-tree of {port} is not the committed port: publish'
                  ' changes to a port as a new version or port version')
  return errors


def findVcpkg(argument):
  if argument:
    return argument
  for variable in ('VCPKG_ROOT', 'VCPKG_INSTALLATION_ROOT'):
    if variable in os.environ:
      found = shutil.which('vcpkg', path=os.environ[variable])
      if found:
        return found
  return shutil.which('vcpkg')


def install(port, baselines, vcpkg, triplet):
  '''Install a port in a new project; return whether that worked.'''
  with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as folder:
    project = pathlib.Path(folder)
    (project/'vcpkg.json').write_text(json.dumps({'dependencies': [port]}))
    (project/'vcpkg-configuration.json').write_text(json.dumps({
      'default-registry': {
        'kind': 'git',
        'repository': VCPKG_REPOSITORY,
        'baseline': VCPKG_BASELINE,
      },
      'registries': [{
        'kind': 'git',
        'repository': REGISTRY.as_posix(),
        'baseline': git('rev-parse', 'HEAD'),
        'packages': sorted(baselines),
      }],
    }))
    return subprocess.run([
      vcpkg, 'install', f'--triplet={triplet}', f'--host-triplet={triplet}',
    ], cwd=project).returncode == 0


def main():
  parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
  parser.add_argument('ports', nargs='+', help='names of the ports to test')
  parser.add_argument('--triplet', default='x64-windows')
  parser.add_argument('--vcpkg', help='path of the vcpkg program')
  args = parser.parse_args()

  vcpkg = findVcpkg(args.vcpkg)
  if vcpkg is None:
    parser.error('vcpkg was not found: use --vcpkg or set VCPKG_ROOT')

  baselines = committedJson('versions/baseline.json')['default']
  errors = []
  for port in args.ports:
    portErrors = checkVersions(port, baselines)
    if not portErrors and not install(port, baselines, vcpkg, args.triplet):
      portErrors = [f'{port} could not be installed for {args.triplet}']
    errors += portErrors
  for error in errors:
    print(f'error: {error}', file=sys.stderr)
  return 1 if errors else 0


if __name__ == '__main__':
  sys.exit(main())
