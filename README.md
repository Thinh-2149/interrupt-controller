# Priority Interrupt Controller

Latch four independent pulse sources. A mask suppresses delivery while retaining the pending event. Acknowledge serves the highest-priority visible source (IRQ 0 first). A new pulse wins over acknowledge on the same edge.

[Interactive demo](https://thinh-2149.github.io/interrupt-controller/) · [GitHub Actions](https://github.com/Thinh-2149/interrupt-controller/actions/workflows/verify.yml)

## Block diagram

```mermaid
flowchart LR
    n0["Pulse latch"]
    n1["Mask filter"]
    n2["Priority encoder"]
    n3["Acknowledge"]
    n0 --> n1 --> n2 --> n3
```

## Signal interface

| Signal | Direction | Width | Meaning |
| --- | --- | ---: | --- |
| `clk` | Input | 1 | Rising-edge clock. |
| `rst` | Input | 1 | Synchronous active-high reset. |
| `pulses` | Input | 4 | One bit per source. |
| `mask` | Input | 4 | One means masked. |
| `ack` | Input | 1 | Serve the currently selected IRQ. |
| `pending` | Output | 4 | Sticky pending events. |
| `irq_valid` | Output | 1 | At least one unmasked request. |
| `irq_id` | Output | 2 | Highest-priority eligible source. |

All sequential state changes on the rising edge of `clk`. Assert `rst` high across a rising edge to reset the controller. Inputs are assumed synchronous in this educational design.

## Try the lab

- **Simultaneous IRQs.** Serve IRQ 1 before IRQ 3.
- **Masked pulse.** Unmask to reveal pending IRQ 2.
- **Pulse during acknowledge.** A new IRQ 0 remains pending.

The live controls use an independent JavaScript model. Open **Recorded RTL samples** for post-edge values written by the SystemVerilog testbench. Hardware ports are hexadecimal, and the cycle counter is decimal. The sample viewer lets you choose any contiguous window from the run.

## Reproduce

On Ubuntu, install Icarus Verilog, Yosys, Node.js and Bash. From the repository root run:

```sh
bash verify.sh
python3 -m http.server 8000 --directory dist
```

Open `http://localhost:8000`. The self-checking testbench stops on the first mismatch. The script also synthesizes the design and checks the netlist with Yosys. The **rtl-verification** Actions artifact includes `trace.vcd`, CSV and JSON samples, simulation and synthesis logs, and the synthesized JSON netlist. After deployment, a browser check opens the public page at 390 px, runs the three scenarios, checks the source link and opens the recorded samples.
