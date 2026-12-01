/* SysY typed three-address IR, executable C11 serialization */
#include <stdint.h>
#include <stddef.h>
#include <math.h>
_Static_assert(sizeof(float) == 4, "SysY requires f32");
extern int32_t getint(void), getch(void), getarray(int32_t *), getfarray(float *);
extern float getfloat(void);
extern void putint(int32_t), putch(int32_t), putfloat(float), putarray(int32_t,int32_t *), putfarray(int32_t,float *);
extern void putf(const char *, ...), _sysy_starttime(int32_t), _sysy_stoptime(int32_t);
float fn_13(float *v_14, int32_t v_15);
int32_t main(void);

float fn_13(float *v_14, int32_t v_15) { /* SysY row_value */
    {
    int32_t ir_t1 = *(&v_15);
    ptrdiff_t ir_t2 = (ptrdiff_t)ir_t1;
    float * ir_t3 = v_14 + ir_t2;
    float ir_t4 = *ir_t3;
    float ir_t5 = (ir_t4) + (0x1.000000p-1f);
    return ir_t5;
    }
}

int32_t main(void) { /* SysY main */
    {
    float v_17[6] = {0};
    float ir_t6 = (float)2;
    v_17[0] = ir_t6;
    float ir_t7 = (float)4;
    v_17[3] = ir_t7;
    v_17[4] = 0x1.600000p2f;
    float v_18;
    ptrdiff_t ir_t8 = (ptrdiff_t)1;
    ptrdiff_t ir_t9 = ir_t8 * 3;
    float * ir_t10 = v_17 + ir_t9;
    float ir_t11 = fn_13(ir_t10, 1);
    v_18 = ir_t11;
    float ir_t12 = *(&v_18);
    putfloat(ir_t12);
    putch(10);
    float ir_t13 = *(&v_18);
    ptrdiff_t ir_t14 = (ptrdiff_t)0;
    ptrdiff_t ir_t15 = ir_t14 * 3;
    ptrdiff_t ir_t16 = (ptrdiff_t)2;
    ptrdiff_t ir_t17 = ir_t15 + ir_t16;
    float * ir_t18 = v_17 + ir_t17;
    float ir_t19 = *ir_t18;
    float ir_t20 = (ir_t13) + (ir_t19);
    int32_t ir_t21 = (int32_t)ir_t20;
    return ir_t21;
    }
}
