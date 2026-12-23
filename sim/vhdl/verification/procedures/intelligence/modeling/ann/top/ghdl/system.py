"""Cross-check both HDL implementations in private simulator libraries."""
import math
import os
from pathlib import Path
import re
import struct
import subprocess
import sys
import tempfile

ROOT = next(p for p in Path(__file__).resolve().parents if (p / 'rtl/verilog/code').is_dir())
GHDL = os.getenv('GHDL', 'ghdl')
STD = ['--std=08', '-frelaxed']
TREES = {'rtl': 'accelerator', 'model': 'model'}


def run(folder, *cmd):
    result = subprocess.run(cmd, cwd=folder, text=True, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, timeout=120)
    if result.returncode:
        raise RuntimeError(result.stdout)
    return result.stdout


def bits(value):
    # Integers are raw words. Floating-point samples use IEEE binary64.
    if isinstance(value, int):
        return value
    return int.from_bytes(struct.pack('>d', value), 'big')


def training():
    # Three time steps, two distinct inputs and one hidden unit.
    h = [.25, .5, 1.]
    s = [.5, 1., 1.5]
    x = [1., -2., 2., -1., 3., 1.]
    streams = dict(X_IN=x, H_IN=h, S_IN=s, A_IN=[.5], I_IN=[.25], F_IN=[.5],
                   O_IN=[.75], R_IN=[2., 3., 4.], RHO_IN=[-2., -1., 1.], XI_IN=[3., 4., 5.])
    for gate in ('fnn', 'pnn', 'activation', 'input', 'forget', 'output'):
        family = gate if gate in ('fnn', 'pnn') else 'lstm'
        unit = (gate + '_' if family == 'lstm' else '') + 'trainer'
        delta = [0.]
        for t in (1, 2):
            dh, ds = h[t] - h[t-1], s[t] - s[t-1]
            delta.append({'activation': ds * .25 * (1 - .5**2),
                          'input': ds * .5 * .25 * .75,
                          'forget': ds * s[t-1] * .5 * .5,
                          'output': dh * math.tanh(.5) * .75 * .25}.get(gate, dh))

        def gradient(values):
            return sum(d * v for d, v in zip(delta, values))

        outputs = {'W_OUT': ('W_OUT_X_ENABLE', [gradient(x[i::2]) for i in range(2)]),
                   'B_OUT': ('B_OUT_L_ENABLE', [sum(delta)])}
        if family != 'pnn':
            for key, axis, sample in [('K', 'K', 'R'), ('D', 'M', 'RHO'), ('V', 'S', 'XI')]:
                outputs[key+'_OUT'] = (key+'_OUT_'+axis+'_ENABLE', [gradient(streams[sample+'_IN'])])
            outputs['U_OUT'] = ('U_OUT_P_ENABLE', [gradient([0.] + h[:-1])])
        yield 'intelligence/training/'+family, unit, dict(streams, SIZE_T_IN=[3], SIZE_X_IN=[2]), outputs

    for shape, rows in [('vector', 1), ('matrix', 2)]:
        width = 2 * rows
        samples = [float(i*i - 3*i) for i in range(3*width)]
        expected = [0.] * width + [2*(a-b) for a, b in zip(samples[width:], samples)]
        inputs = dict(SIZE_T_IN=[3], SIZE_R_IN=[rows], SIZE_L_IN=[2], LENGTH_IN=[2.],
                      X_IN=samples[:1] + [0.] + samples[1:], X_IN_L_ENABLE=[1, 0, 1])
        yield ('intelligence/training/differentiation', 'trainer_'+shape+'_differentiation',
               inputs, {'Y_OUT': ('Y_OUT_L_ENABLE', expected)})


def cases(tree):
    yield from training()
    # Two positions with unequal softmax weights, recurrent and context terms.
    data = dict(SIZE_L_IN=[2], SIZE_X_IN=[2], X_IN=[.5, 1.], W_IN=[1., -1., 2., .5],
                U_IN=[.5, .25, -1., 2.], H_IN=[1., -1.], V_IN=[.25, 1.], XI_IN=[2.],
                K_IN=[1., 0.], R_IN=[1.], D_IN=[1., 2.], RHO_IN=[.5], B_IN=[.25, -.5])
    alpha = 1/(1+math.exp(-1))
    activation = [.25 - .5 + .25 + .5 + .5*alpha, -.5 + 1.5 - 3 + 2 + (1-alpha)]
    yield ('intelligence/modeling/ann/top', 'controller', data,
           {'H_OUT': ('H_OUT_ENABLE', [1/(1+math.exp(-x)) for x in activation])})
    for bias in (-64., -40., -1., 0., 1., 40.):
        yield ('intelligence/modeling/ann/top', 'controller', {'B_IN': [bias]},
               {'H_OUT': ('H_OUT_ENABLE', [1/(1+math.exp(-bias))])})
    yield ('algebra/vector', 'dot_product', dict(DATA_A_IN=[1.5], DATA_B_IN=[2.], LENGTH_IN=[3]),
           {'DATA_OUT': ('DATA_OUT_ENABLE', [3., 6., 9.])})
    for shape, suffix, count in [('matrix', 'J', 4), ('tensor', 'K', 8)]:
        samples = [float(i) for i in range(1, count+1)]
        expected = [samples[i+j] for i in range(0, count, 4) for j in (0, 2, 1, 3)]
        inputs = dict(SIZE_I_IN=[2], SIZE_J_IN=[2], SIZE_K_IN=[2],
                      DATA_IN=[x for value in samples for x in (value, value)])
        yield ('algebra/'+shape, shape+'_transpose', inputs,
               {'DATA_OUT': ('DATA_OUT_'+suffix+'_ENABLE', expected)})
    for shape, enable, count in [('scalar', 'READY', 1), ('vector', 'DATA_OUT_ENABLE', 2),
                                  ('matrix', 'DATA_OUT_J_ENABLE', 4)]:
        inputs = dict(SIZE_IN=[2], SIZE_I_IN=[2], SIZE_J_IN=[2], DATA_IN=[-1.])
        yield ('math/'+shape, shape+'_logistic_function', inputs,
               {'DATA_OUT': (enable, [1/(1+math.e)] * count)})
    if tree == 'rtl':
        yield ('algebra/vector', 'vector_transpose',
               dict(DATA_A_IN=[1.5], DATA_B_IN=[2.], LENGTH_IN=[16]),
               {'DATA_OUT': ('DATA_OUT_ENABLE', [3.*i for i in range(1, 17)])})
    for n, (shape, suffix) in enumerate([('scalar', ''), ('vector', 'ENABLE'),
                                          ('matrix', 'J_ENABLE'), ('tensor', 'K_ENABLE')]):
        inputs = dict(DATA_A_IN=[7], DATA_B_IN=[5], SIZE_IN=[2], SIZE_I_IN=[2],
                      SIZE_J_IN=[2], SIZE_K_IN=[2])
        yield ('arithmetic/integer/'+shape, shape+'_integer_adder', inputs,
               {'DATA_OUT': ('DATA_OUT_'+suffix if suffix else 'READY', [12]*(2**n))})


def module_ports(source):
    """Read project ANSI headers independently of line wrapping and alignment."""
    source = re.sub(r'/\*.*?\*/|//[^\n]*', '', source, flags=re.S)
    for unit, header in re.findall(r'\bmodule\s+(\w+)\b(.*?);', source, re.S):
        ports = []
        # The final parenthesized list follows the optional parameter list.
        for item in header.rsplit('(', 1)[-1].rstrip().removesuffix(')').split(','):
            port = re.fullmatch(r'\s*(input|output|inout)\s+(?:(?:logic|wire|reg|signed)\s+)*'
                                r'(\[[^\]]+\])?\s*(\w+)\s*', item)
            if port:
                direction, width, name = port.groups()
            elif ports and item.strip().isidentifier():
                name = item.strip()
            else:
                raise ValueError(f'{unit}: unsupported port declaration {item}')
            ports.append((direction, width, name))
        yield unit, ports


def bench(unit, header, inputs, outputs, sv):
    # Use named connections so different declaration orders are harmless.
    ports = dict(module_ports(header))[unit]
    declarations, mapping, drive, monitor = [], [], [], []
    for direction, width, name in ports:
        size = 1 if not width else 4 if 'CONTROL_SIZE' in width else 64
        if sv:
            mapping.append(f'.{name}({name})')
        else:
            mapping.append(f'{name} => {name}')
        if name in ('CLK', 'START', 'RST'):
            continue
        if sv:
            kind = 'reg' if direction == 'input' else 'wire'
            declarations.append(f'{kind} [{size-1}:0] {name};')
        else:
            kind = 'std_logic' if size == 1 else f'std_logic_vector({size-1} downto 0)'
            declarations.append(f'signal {name} : {kind};')
        if direction == 'output':
            continue
        default = int(name.startswith('SIZE_') or name.endswith('_ENABLE'))
        values = inputs.get(name, [default])
        # Present sample zero before START and hold it through the first input cycle.
        for i, value in enumerate(values):
            cycle = 0 if i == 0 else i + 1
            raw = f'{bits(value):0{max(1, size//4)}X}'
            if sv:
                drive.append(f"if (cycle == {cycle}) {name} = {size}'h{raw};")
            else:
                literal = f"'{raw}'" if size == 1 else f'x"{raw}"'
                drive.append(f'if cycle = {cycle} then {name} <= {literal}; end if;')
    for key, (enable, _) in outputs.items():
        if sv:
            monitor.append(f'if ({enable}) $display("SAMPLE {key} %h", {key});')
        else:
            monitor.append(f"""if {enable} = '1' then report "SAMPLE {key} " & to_hstring({key}); end if;""")
    if sv:
        return f"""
module parity_tb;
  reg CLK=0, RST=0, START=0;
  always #5 CLK=~CLK;
  integer cycle;
  {' '.join(declarations)}
  {unit} dut({', '.join(mapping)});
  initial begin
    repeat(2) @(negedge CLK);
    RST=1; START=1;
    for(cycle=0; cycle<5000; cycle=cycle+1) begin
      {' '.join(drive)}
      @(negedge CLK);
      START=0;
      if(cycle>0) begin
        {' '.join(monitor)}
        if(READY) begin $display("DONE %d",cycle); $finish; end
      end
    end
    $fatal(1,"Timeout");
  end
endmodule
"""
    return f"""
library ieee;
use ieee.std_logic_1164.all;
entity parity_tb is end;
architecture test of parity_tb is
  signal CLK, RST, START : std_logic := '0';
  {' '.join(declarations)}
begin
  CLK <= not CLK after 5 ns;
  dut : entity work.{unit} port map ({', '.join(mapping)});
  process begin
    wait until falling_edge(CLK);
    wait until falling_edge(CLK);
    RST <= '1'; START <= '1';
    for cycle in 0 to 4999 loop
      {' '.join(drive)}
      wait until falling_edge(CLK);
      START <= '0';
      if cycle > 0 then
        {' '.join(monitor)}
        if READY = '1' then report "DONE " & integer'image(cycle); std.env.finish; end if;
      end if;
    end loop;
    report "Timeout" severity failure;
  end process;
end;
"""


def exercise(tree, directory, name, inputs, outputs, sv):
    prefix = TREES[tree]
    unit = prefix+'_'+name
    lang, suffix = ('verilog', '.sv') if sv else ('vhdl', '.vhd')
    root = ROOT/tree/lang/'code'
    header = (ROOT/tree/'verilog/code'/directory/(unit+'.sv')).read_text()
    packages = ['arithmetic', 'math', 'core' if tree == 'rtl' else 'ann_controller']
    sources = [next((root/'pkg').rglob(f'{prefix}_{k}_{lang}_pkg{suffix}')) for k in packages]
    if name.endswith('_logistic_function'):
        if name != 'scalar_logistic_function':
            sources.append(root/'math/scalar'/(prefix+'_scalar_logistic_function'+suffix))
    if name == 'vector_transpose':
        sources.append(root/directory/('accelerator_dot_product'+suffix))
    if name.endswith('_integer_adder') and name != 'scalar_integer_adder':
        sources.append(root/'arithmetic/integer/scalar'/(prefix+'_scalar_integer_adder'+suffix))
    sources.append(root/directory/(unit+suffix))
    with tempfile.TemporaryDirectory() as work:
        tb = Path(work)/('parity_tb'+suffix)
        tb.write_text(bench(unit, header, inputs, outputs, sv))
        if sv:
            run(work, 'iverilog', '-g2012', '-s', 'parity_tb', '-o', 'test', *sources, tb)
            log = run(work, 'vvp', 'test')
        else:
            run(work, GHDL, '-a', *STD, *sources, tb)
            log = run(work, GHDL, '-r', *STD, 'parity_tb', '--assert-level=error',
                      '--ieee-asserts=disable-at-0')
    done = re.search(r'DONE\s+(\d+)', log)
    if not done:
        raise ValueError('Missing READY')
    for key, (_, expected) in outputs.items():
        samples = re.findall(r'SAMPLE '+key+r' (\S+)', log)
        if len(samples) != len(expected):
            raise ValueError(f'{key}: expected {len(expected)} samples, got {samples}')
        for sample, value in zip(samples, expected):
            # Integers and zero are exact. Allow rounding in normal binary64 results.
            word = int(sample, 16)
            if isinstance(value, int):
                match = word == value
            else:
                actual = struct.unpack('>d', word.to_bytes(8, 'big'))[0]
                limit = 0 if not value else 32 * math.ulp(value)
                if 0 < abs(value) < 1e-14:
                    limit = 2e-13 * abs(value)
                match = abs(actual - value) <= limit
            if not match:
                raise ValueError(f'{key}: got {sample}, expected {bits(value):016X}')
    return int(done[1]), re.findall(r'SAMPLE (\w+) (\S+)', log.upper())


def parity():
    failed = passed = 0
    for tree in TREES:
        for directory, name, inputs, outputs in cases(tree):
            previous = None
            for sv in (True, False):
                label = (tree, 'SV' if sv else 'VHDL', directory, name, inputs.get('B_IN', ''))
                try:
                    cycles, samples = exercise(tree, directory, name, inputs, outputs, sv)
                    if tree == 'rtl' and previous is not None and samples != previous:
                        raise ValueError('Different binary64 words in SV and VHDL')
                    previous = samples
                except (RuntimeError, ValueError, IndexError) as error:
                    failed += 1
                    print('FAIL', *label, error, flush=True)
                else:
                    passed += 1
                    print('PASS', *label, cycles, 'cycles', flush=True)
    print(passed, 'passed,', failed, 'failed')
    if failed:
        sys.exit(1)


def profile(path):
    # These are mutually exclusive implementations with a shared public name.
    directory = path.parent.as_posix()
    if directory.startswith('arithmetic/definition/'):
        return 'definition'
    if directory.startswith('intelligence/modeling/') and path.parent.name in ('standard', 'convolutional'):
        return directory
    if directory == 'intelligence/training/pnn':
        return 'pnn'
    return 'main'


def order(path):
    text = path.as_posix()
    if text.startswith('pkg/'):
        return 0 if '_arithmetic_' in text else 1 if '_math_' in text else 2
    if text.startswith('architecture/'):
        if 'interface/' in text:
            return 9
        if '/pu/common/' in text:
            return 6 if '_top.' in text else 7
        return 8
    return 5 if 'vector_transpose' in text else 4


def check_ports(sv, vh):
    """Compare named interfaces, including grouped declarations and bus widths."""
    vhdl = re.sub(r'--.*', '', vh.read_text()).lower()
    for unit, ports in module_ports(sv.read_text()):
        entity = re.search(r'\bentity\s+'+unit+r'\s+is\b(.*?)\bend\b', vhdl, re.S)
        if not entity:
            raise ValueError(f'{vh}: missing counterpart of {unit}')
        actual, expected = {}, {}
        for direction, width, name in ports:
            mode = {'input': 'in', 'output': 'out', 'inout': 'inout'}[direction]
            actual[name.lower()] = mode + re.sub(r'\s+', '', width or '').lower()
        for names, spec in re.findall(r'^\s*([\w ,]+)\s*:\s*((?:inout|in|out)\b[^;\n]+)',
                                      entity[1], re.M):
            spec = re.sub(r'\s+', '', spec.split(':=')[0])
            spec = spec.replace('std_logic_vector(', '[').replace('downto', ':').replace(')', ']')
            for name in names.split(','):
                expected[name.strip()] = re.sub(r'ann_word(?:_t)?$', '[63:0]', spec.replace('std_logic', ''))
        if actual != expected:
            raise ValueError(f'{sv}: {unit} port differences {actual.items() ^ expected.items()}')


def audit():
    for tree in TREES:
        for lang, suffix in [('vhdl', '.vhd'), ('verilog', '.sv')]:
            root = ROOT/tree/lang/'code'
            groups = {}
            paths = sorted(p.relative_to(root) for p in root.rglob('*'+suffix))
            for path in sorted(paths, key=order):
                if lang == 'verilog' and path.parts[0] != 'pkg':
                    check_ports(root/path, ROOT/tree/'vhdl/code'/path.with_suffix('.vhd'))
                groups.setdefault(profile(path), []).append(path)
            common = [p for p in groups['main'] if p.parts[0] == 'pkg']
            for variant, files in groups.items():
                sources = files if variant == 'main' else common + files
                units = {}
                for path in sources:
                    text = (root/path).read_text()
                    if lang == 'vhdl':
                        names = re.findall(r'^\s*entity\s+(\w+)\s+is\b', text.lower(), re.M)
                    else:
                        names = re.findall(r'^\s*module\s+(\w+)', text, re.M)
                    for name in names:
                        if name in units:
                            raise ValueError(f'{name} declared by both {units[name]} and {path}')
                        units[name] = path
                with tempfile.TemporaryDirectory() as work:
                    args = [root/p for p in sources]
                    if lang == 'vhdl':
                        run(work, GHDL, '-a', *STD, *args)
                    else:
                        run(work, 'iverilog', '-g2012', '-tnull', *args)
                print('PASS', tree, lang, variant, len(files), 'files', flush=True)


if __name__ == '__main__':
    {'audit': audit, 'parity': parity}[sys.argv[1]]()
