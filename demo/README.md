# Bifurcation diagram of the logistic map

![Bifurcation diagram](bifurcation.png)

The [note](logistic.md) explains the map and the figure. In Kitty or Ghostty, `purrtex demo/logistic.md` shows it with typeset math.

| File | Content |
|---|---|
| `bifurcation.jl` | computes the histogram on one CPU core and writes `bifurcation.csv` |
| `bifurcation_metal.jl` | the same on all CPU cores and on the GPU, with timings |
| `plot.py` | draws `bifurcation.png` |
| `logistic.md` | the note |
| `latex.md` | how to write LaTeX in Kitty, with the example below |
| `photon_sphere.tex`, `.pdf` | a two-page note on the photon sphere of a black hole, in REVTeX |
| `build.sh` | builds it, with `references.bib` from INSPIRE |
| `photon_sphere.py` | draws its figures in `figures/`, in the style [amore](https://github.com/subhodeeps/amore.mplstyle) |

The functions in `bifurcation.jl` are from [compy_phys_julia](https://github.com/subhodeeps/compy_phys_julia).

## On the CPU

```bash
julia bifurcation.jl     # writes bifurcation.csv
python plot.py           # draws bifurcation.png, needs numpy, matplotlib and LaTeX
```

## On the GPU

`bifurcation_metal.jl` uses [Metal.jl](https://metal.juliagpu.org/stable/), which needs an Apple Silicon Mac. Install it once in this folder:

```bash
julia --project=. -e 'using Pkg; Pkg.instantiate()'
```

Then run

```bash
julia -t auto --project=. bifurcation_metal.jl        # times both, writes bifurcation_metal.csv
julia -t auto --project=. bifurcation_metal.jl 30     # then loads the CPU and the GPU for 30 s
python plot.py bifurcation_metal.csv                  # draws bifurcation_metal.png
```

With a number of seconds, the script repeats both calculations at the same time and prints their rates every 2 s. Run `mactop` in another window to see the load.

On a MacBook Pro with an M5 (10 CPU cores, 10 GPU cores):

| | Orbits per value of $\alpha$ | Iterations | Time | Iterations per second |
|---|---|---|---|---|
| CPU, 10 threads, Float64 | 1 | $1.9 \times 10^8$ | 0.04 s | $5 \times 10^9$ |
| GPU, two Float32 | 1024 | $3.4 \times 10^{10}$ | 0.48 s | $7 \times 10^{10}$ |

## Precision on the GPU

Apple GPUs have no Float64. In Float32 the orbits fall into short cycles, which changes the histogram: for the worst value of $\alpha$, 95% of the visits moved to other bins. More orbits do not help, because they fall into the same cycles.

The kernel therefore stores each number as a sum of two Float32, which carries about 48 bits. The error of a product comes from a fused multiply-add. With this arithmetic the histograms of the GPU and the CPU differ by at most 4.5% for any $\alpha$. Two CPU runs over different parts of the same orbit differ by up to 5.9%, so the remainder is sampling noise.
