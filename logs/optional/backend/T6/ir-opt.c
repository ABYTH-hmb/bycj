/* SysY typed three-address IR, executable C11 serialization */
#include <stdint.h>
#include <stddef.h>
#include <math.h>
_Static_assert(sizeof(float) == 4, "SysY requires f32");
extern int32_t getint(void), getch(void), getarray(int32_t *), getfarray(float *);
extern float getfloat(void);
extern void putint(int32_t), putch(int32_t), putfloat(float), putarray(int32_t,int32_t *), putfarray(int32_t,float *);
extern void putf(const char *, ...), _sysy_starttime(int32_t), _sysy_stoptime(int32_t);
int32_t main(void);

int32_t main(void) { /* SysY main */
    {
    float v_14;
    v_14 = 0x1.800000p1f;
    float v_15;
    float ir_t1 = (float)2;
    float ir_t2 = *(&v_14);
    float ir_t3 = (ir_t1) * (ir_t2);
    v_15 = ir_t3;
    float ir_t4 = *(&v_15);
    int32_t ir_t5 = (int32_t)ir_t4;
    return ir_t5;
    }
}

