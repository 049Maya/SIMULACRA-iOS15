#include "Motion.h"
#include <assert.h>
#include <math.h>
#include <stdio.h>
#define near(a,b) assert(fabs((a)-(b)) < 1e-12)

static Flight replay(int hz) {
    Motion m = motionStart(-.6,8./9);
    int inputs[] = {113,401,798,1200,1597,1870};
    int jitter[] = {8,47,19,6,33};
    double t = 0;
    int next = 0;
    for(int i=1; t<2; i++) {
        double end = fmin(2,hz ? (double)i/hz : t+jitter[i%5]/1000.);
        while(next<6 && inputs[next]/1000. <= end) {
            double tap = inputs[next++]/1000.;
            motionAdvance(&m,tap-t);
            motionFlap(&m);
            t = tap;
        }
        motionAdvance(&m,end-t);
        t=end;
    }
    return motionRead(&m);
}

int main(void) {
    Motion m = motionStart(-.6,8./9);
    near(m.state.x,-.24); near(m.state.y,0); near(m.state.velocity,0);
    motionAdvance(&m,1./60);
    near(m.state.velocity,-.05); near(m.state.y,-.05/60);
    motionFlap(&m); motionFlap(&m);
    near(m.state.velocity,1); assert(m.state.flaps==2);
    motionAdvance(&m,1./60);
    near(m.state.y,.90/60);
    motionAdvance(&m,.008);
    motionReset(&m);
    assert(!m.state.flaps && !m.state.ticks && !m.remainder && !m.state.y && !m.state.velocity);
    motionAdvance(&m,NAN); motionAdvance(&m,INFINITY); motionAdvance(&m,-1);
    assert(!m.state.ticks);
    motionAdvance(&m,1e300); assert(m.state.ticks==15);
    for(int i=0;i<100000;i++) motionAdvance(&m,.25);
    near(m.state.y,-.6); near(m.state.velocity,0);
    for(int i=0;i<100;i++) { motionFlap(&m); motionAdvance(&m,.1); }
    near(m.state.y,8./9); near(m.state.velocity,.7);
    Flight ref = replay(60);
    int rates[] = {30,60,90,120,0};
    for(int i=0;i<5;i++) {
        Flight s = replay(rates[i]);
        assert(s.ticks==120 && s.flaps==6);
        near(s.y,ref.y); near(s.velocity,ref.velocity);
        printf("%d %.12f %.12f\n",rates[i],s.y,s.velocity);
    }
}
