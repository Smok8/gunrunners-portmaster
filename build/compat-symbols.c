/* Gunrunners PortMaster compat symbols.
 * __frexpl: la libstdc++ estatica de jammy referencia ese alias
 * interno de glibc, que libc/libm dinamicas no exportan (leccion
 * Witch Blast v1.1: crash en partida, exit 127).
 * hypot/hypotf: los headers de jammy los redirigen a GLIBC_2.35;
 * definiendolos aqui el binario queda en GLIBC max 2.34 y arranca
 * en firmwares mas viejos. Implementacion con escalado para no
 * desbordar con valores grandes. */
#include <math.h>

long double __frexpl(long double x, int *exp)
{
    return frexpl(x, exp);
}

double hypot(double x, double y)
{
    x = fabs(x); y = fabs(y);
    if (x < y) { double t = x; x = y; y = t; }
    if (x == 0.0) return 0.0;
    double r = y / x;
    return x * sqrt(1.0 + r * r);
}

float hypotf(float x, float y)
{
    x = fabsf(x); y = fabsf(y);
    if (x < y) { float t = x; x = y; y = t; }
    if (x == 0.0f) return 0.0f;
    float r = y / x;
    return x * sqrtf(1.0f + r * r);
}
