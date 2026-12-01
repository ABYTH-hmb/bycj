/* SysY typed three-address IR, executable C11 serialization */
#include <stdint.h>
#include <stddef.h>
#include <math.h>
_Static_assert(sizeof(float) == 4, "SysY requires f32");
extern int32_t getint(void), getch(void), getarray(int32_t *), getfarray(float *);
extern float getfloat(void);
extern void putint(int32_t), putch(int32_t), putfloat(float), putarray(int32_t,int32_t *), putfarray(int32_t,float *);
extern void putf(const char *, ...), _sysy_starttime(int32_t), _sysy_stoptime(int32_t);
static int32_t v_13[1] = {0};
int32_t fn_14(int32_t *v_15);
int32_t main(void);

int32_t fn_14(int32_t *v_15) { /* SysY keep */
    {
    return 7;
    }
}

int32_t main(void) { /* SysY main */
    {
    int32_t v_17[1];
    int32_t ir_t1 = fn_14(v_17);
    return ir_t1;
    }
}
