/* SysY typed three-address IR, executable C11 serialization */
#include <stdint.h>
#include <stddef.h>
#include <math.h>
_Static_assert(sizeof(float) == 4, "SysY requires f32");
extern int32_t getint(void), getch(void), getarray(int32_t *), getfarray(float *);
extern float getfloat(void);
extern void putint(int32_t), putch(int32_t), putfloat(float), putarray(int32_t,int32_t *), putfarray(int32_t,float *);
extern void putf(const char *, ...), _sysy_starttime(int32_t), _sysy_stoptime(int32_t);
static int32_t v_13[6] = {
    [0] = 3,
    [3] = 2,
    [4] = 4,
};
static float v_14 = 0x1.800000p0f;
static int32_t v_15 = 0;
int32_t fn_16(void);
float fn_17(float *v_18, int32_t v_19);
int32_t main(void);

int32_t fn_16(void) { /* SysY inc */
    {
    int32_t ir_t1 = *(&v_15);
    int32_t ir_t2 = (ir_t1) + (1);
    *(&v_15) = ir_t2;
    int32_t ir_t3 = *(&v_15);
    return ir_t3;
    }
}

float fn_17(float *v_18, int32_t v_19) { /* SysY bias */
    {
    int32_t ir_t4 = *(&v_19);
    ptrdiff_t ir_t5 = (ptrdiff_t)ir_t4;
    float * ir_t6 = v_18 + ir_t5;
    float ir_t7 = *ir_t6;
    float ir_t8 = *(&v_14);
    float ir_t9 = (ir_t7) + (ir_t8);
    return ir_t9;
    }
}

int32_t main(void) { /* SysY main */
    {
    float v_21[6] = {0};
    v_21[0] = 0x1.400000p0f;
    v_21[3] = 0x1.400000p1f;
    v_21[4] = 0x1.800000p1f;
    int32_t v_22;
    v_22 = 0;
    int32_t v_23;
    v_23 = 0;
ir_while10: ;
    int32_t ir_t13 = *(&v_22);
    int32_t ir_t14 = (ir_t13) < (4);
    if (ir_t14 != 0) goto ir_body12; else goto ir_exit11;
ir_body12: ;
    {
    int32_t ir_t15 = *(&v_22);
    int32_t ir_t16 = (ir_t15) + (1);
    *(&v_22) = ir_t16;
    int32_t ir_t19 = *(&v_22);
    int32_t ir_t20 = (ir_t19) == (2);
    if (ir_t20 != 0) goto ir_if17; else goto ir_join18;
ir_if17: ;
    goto ir_while10;
ir_join18: ;
    int32_t v_24;
    v_24 = 0;
ir_while21: ;
    int32_t ir_t24 = *(&v_24);
    int32_t ir_t25 = (ir_t24) < (3);
    if (ir_t25 != 0) goto ir_body23; else goto ir_exit22;
ir_body23: ;
    {
    int32_t ir_t26 = *(&v_24);
    int32_t ir_t27 = (ir_t26) + (1);
    *(&v_24) = ir_t27;
    int32_t ir_t30 = *(&v_24);
    int32_t ir_t31 = (ir_t30) == (2);
    if (ir_t31 != 0) goto ir_if28; else goto ir_join29;
ir_if28: ;
    goto ir_exit22;
ir_join29: ;
    int32_t ir_t32 = *(&v_23);
    int32_t ir_t33 = *(&v_22);
    int32_t ir_t34 = (ir_t32) + (ir_t33);
    *(&v_23) = ir_t34;
    }
    goto ir_while21;
ir_exit22: ;
    }
    goto ir_while10;
ir_exit11: ;
    int32_t ir_t38 = *(&v_15);
    if (ir_t38 != 0) goto ir_rhs37; else goto ir_join36;
ir_rhs37: ;
    int32_t ir_t39 = fn_16();
    if (ir_t39 != 0) goto ir_if35; else goto ir_join36;
ir_if35: ;
    *(&v_23) = 99;
ir_join36: ;
    if (1 != 0) goto ir_if40; else goto ir_rhs42;
ir_rhs42: ;
    int32_t ir_t43 = fn_16();
    if (ir_t43 != 0) goto ir_if40; else goto ir_join41;
ir_if40: ;
    int32_t ir_t44 = *(&v_23);
    ptrdiff_t ir_t45 = (ptrdiff_t)1;
    ptrdiff_t ir_t46 = ir_t45 * 3;
    ptrdiff_t ir_t47 = (ptrdiff_t)1;
    ptrdiff_t ir_t48 = ir_t46 + ir_t47;
    int32_t * ir_t49 = v_13 + ir_t48;
    int32_t ir_t50 = *ir_t49;
    int32_t ir_t51 = (ir_t44) + (ir_t50);
    *(&v_23) = ir_t51;
ir_join41: ;
    float v_25;
    ptrdiff_t ir_t52 = (ptrdiff_t)1;
    ptrdiff_t ir_t53 = ir_t52 * 3;
    float * ir_t54 = v_21 + ir_t53;
    float ir_t55 = fn_17(ir_t54, 0);
    v_25 = ir_t55;
    int32_t ir_t56 = *(&v_23);
    putint(ir_t56);
    putch(32);
    float ir_t57 = *(&v_25);
    putfloat(ir_t57);
    putch(32);
    int32_t ir_t58 = *(&v_15);
    putint(ir_t58);
    putch(10);
    int32_t ir_t59 = *(&v_23);
    float ir_t60 = (float)ir_t59;
    float ir_t61 = *(&v_25);
    float ir_t62 = (ir_t60) + (ir_t61);
    int32_t ir_t63 = (int32_t)ir_t62;
    return ir_t63;
    }
}
