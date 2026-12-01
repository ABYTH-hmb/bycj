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
    int32_t v_14[10];
    int32_t v_15;
    v_15 = 0;
ir_while1: ;
    int32_t ir_t4 = *(&v_15);
    int32_t ir_t5 = (ir_t4) < (10);
    if (ir_t5 != 0) goto ir_body3; else goto ir_exit2;
ir_body3: ;
    {
    int32_t ir_t6 = *(&v_15);
    ptrdiff_t ir_t7 = (ptrdiff_t)ir_t6;
    int32_t * ir_t8 = v_14 + ir_t7;
    int32_t ir_t9 = *(&v_15);
    *ir_t8 = ir_t9;
    int32_t ir_t10 = *(&v_15);
    int32_t ir_t11 = (ir_t10) + (1);
    *(&v_15) = ir_t11;
    }
    goto ir_while1;
ir_exit2: ;
    ptrdiff_t ir_t12 = (ptrdiff_t)9;
    int32_t * ir_t13 = v_14 + ir_t12;
    int32_t ir_t14 = *ir_t13;
    return ir_t14;
    }
}

