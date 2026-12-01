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
    int32_t v_14;
    if (0 != 0) goto ir_if1; else goto ir_else3;
ir_if1: ;
    *(&v_14) = 1;
    goto ir_join2;
ir_else3: ;
    *(&v_14) = 2;
ir_join2: ;
    int32_t ir_t4 = *(&v_14);
    return ir_t4;
    }
}
