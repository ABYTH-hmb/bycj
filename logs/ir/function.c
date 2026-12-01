/* SysY typed three-address IR, executable C11 serialization */
#include <stdint.h>
#include <stddef.h>
#include <math.h>
_Static_assert(sizeof(float) == 4, "SysY requires f32");
extern int32_t getint(void), getch(void), getarray(int32_t *), getfarray(float *);
extern float getfloat(void);
extern void putint(int32_t), putch(int32_t), putfloat(float), putarray(int32_t,int32_t *), putfarray(int32_t,float *);
extern void putf(const char *, ...), _sysy_starttime(int32_t), _sysy_stoptime(int32_t);
int32_t fn_13(int32_t v_14);
int32_t main(void);

int32_t fn_13(int32_t v_14) { /* SysY fold */
    {
    int32_t ir_t3 = *(&v_14);
    int32_t ir_t4 = (ir_t3) <= (1);
    if (ir_t4 != 0) goto ir_if1; else goto ir_join2;
ir_if1: ;
    int32_t ir_t5 = *(&v_14);
    return ir_t5;
ir_join2: ;
    int32_t ir_t6 = *(&v_14);
    int32_t ir_t7 = *(&v_14);
    int32_t ir_t8 = (ir_t7) - (1);
    int32_t ir_t9 = fn_13(ir_t8);
    int32_t ir_t10 = (ir_t6) + (ir_t9);
    return ir_t10;
    }
}

int32_t main(void) { /* SysY main */
    {
    int32_t v_16;
    int32_t ir_t11 = fn_13(4);
    v_16 = ir_t11;
    int32_t ir_t12 = *(&v_16);
    putint(ir_t12);
    putch(10);
    int32_t ir_t13 = *(&v_16);
    return ir_t13;
    }
}
