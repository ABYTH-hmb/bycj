/* SysY typed three-address IR, executable C11 serialization */
#include <stdint.h>
#include <stddef.h>
#include <math.h>
_Static_assert(sizeof(float) == 4, "SysY requires f32");
extern int32_t getint(void), getch(void), getarray(int32_t *), getfarray(float *);
extern float getfloat(void);
extern void putint(int32_t), putch(int32_t), putfloat(float), putarray(int32_t,int32_t *), putfarray(int32_t,float *);
extern void putf(const char *, ...), _sysy_starttime(int32_t), _sysy_stoptime(int32_t);
static int32_t v_13 = 0;
int32_t fn_14(void);
int32_t main(void);

int32_t fn_14(void) { /* SysY tick */
    {
    int32_t ir_t1 = *(&v_13);
    int32_t ir_t2 = (ir_t1) + (1);
    *(&v_13) = ir_t2;
    int32_t ir_t3 = *(&v_13);
    return ir_t3;
    }
}

int32_t main(void) { /* SysY main */
    {
    int32_t v_16;
    v_16 = 0;
    int32_t ir_t7 = *(&v_16);
    if (ir_t7 != 0) goto ir_rhs6; else goto ir_join5;
ir_rhs6: ;
    int32_t ir_t8 = fn_14();
    if (ir_t8 != 0) goto ir_if4; else goto ir_join5;
ir_if4: ;
    *(&v_13) = 90;
ir_join5: ;
    if (1 != 0) goto ir_if9; else goto ir_rhs11;
ir_rhs11: ;
    int32_t ir_t12 = fn_14();
    if (ir_t12 != 0) goto ir_if9; else goto ir_join10;
ir_if9: ;
    *(&v_16) = 1;
ir_join10: ;
    int32_t ir_t16 = *(&v_16);
    if (ir_t16 != 0) goto ir_rhs15; else goto ir_join14;
ir_rhs15: ;
    int32_t ir_t17 = fn_14();
    if (ir_t17 != 0) goto ir_if13; else goto ir_join14;
ir_if13: ;
    *(&v_16) = 2;
ir_join14: ;
    int32_t ir_t18 = *(&v_13);
    putint(ir_t18);
    putch(32);
    int32_t ir_t19 = *(&v_16);
    putint(ir_t19);
    putch(10);
    int32_t ir_t20 = *(&v_13);
    return ir_t20;
    }
}
