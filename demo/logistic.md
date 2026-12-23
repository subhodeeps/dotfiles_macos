# The logistic map

A population $x_n \in [0, 1]$ grows at rate $\alpha$ and is held back by crowding:

$$x_{n+1} = f(x_n) = \alpha\, x_n (1 - x_n), \qquad 0 \le \alpha \le 4$$

## Fixed points

Solving $f(x^*) = x^*$ gives $x^* = 0$ and $x^* = 1 - 1/\alpha$. A fixed point attracts when $|f'(x^*)| < 1$, and $f'(x) = \alpha(1 - 2x)$, so extinction is stable for $\alpha < 1$ and the second point for $1 < \alpha < 3$.

## Period doubling

At $\alpha = 3$ the slope reaches $-1$ and the orbit starts to alternate between

$$x_\pm = \frac{\alpha + 1 \pm \sqrt{(\alpha - 3)(\alpha + 1)}}{2\alpha}$$

This cycle splits in turn at $\alpha = 1 + \sqrt{6} \approx 3.449$, then again and again, ever faster. The gaps shrink by Feigenbaum's constant, the same for every map with a quadratic peak:

$$\delta = \lim_{k \to \infty} \frac{\alpha_k - \alpha_{k-1}}{\alpha_{k+1} - \alpha_k} = 4.6692\ldots$$

## Chaos

The doublings pile up at $\alpha_\infty \approx 3.5699$. Beyond it, nearby orbits separate as $e^{\lambda n}$, with Lyapunov exponent

$$\lambda = \lim_{N \to \infty} \frac{1}{N} \sum_{n=0}^{N-1} \ln \left| f'(x_n) \right|$$

Chaos means $\lambda > 0$. It is broken by periodic windows, the widest at $\alpha = 1 + \sqrt{8} \approx 3.828$, where period 3 appears. At $\alpha = 4$ the map is solvable: $\lambda = \ln 2$, and orbits fill $[0, 1]$ with density

$$\rho(x) = \frac{1}{\pi \sqrt{x (1 - x)}}$$

## The figure

Each column of [bifurcation.png](bifurcation.png) is a histogram of the orbit at one $\alpha$, after the first 20,000 steps are dropped. Bright curves are the images $f^k(1/2)$ of the peak, where orbits bunch up.
