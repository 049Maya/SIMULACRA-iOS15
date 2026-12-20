#include "Motion.h"
#include <assert.h>
#include <math.h>
#include <stdio.h>

static Course replay(int hz) {
    Course c = courseStart(42);
    courseAdvance(&c,.25);
    assert(!c.motion.state.ticks && c.phase == CourseReady);
    for(int i=0;i<3*hz;i++) {
        if(i%(hz*2/3)==0) courseTap(&c);
        courseAdvance(&c,1./hz);
    }
    assert(c.phase==CoursePlaying && c.score==0 && c.motion.state.ticks==180);
    return c;
}

int main(void) {
    Course c = replay(60);
    int rates[]={30,90,120};
    for(int i=0;i<3;i++) assert(replay(rates[i]).motion.state.y==c.motion.state.y);
    for(int i=0;i<8;i++) courseAdvance(&c,.25);
    assert(c.phase==CourseOver && c.motion.state.y==-.6);
    courseTap(&c);
    assert(c.score==0 && c.motion.state.flaps==1 && !c.motion.state.ticks);
    c.gates[0]=(Gate){.x=-.06,.center=.4,.gap=.45};
    courseAdvance(&c,2./60);
    assert(!c.contact);
    courseAdvance(&c,3./60);
    assert(c.contact==3 && c.phase==CoursePlaying);
    c.gates[0].center=.1;
    courseAdvance(&c,1./60);
    assert(!c.contact);
    c.gates[0].center=.4;
    courseAdvance(&c,4./60);
    assert(c.phase==CourseOver && c.contact==4);
    courseTap(&c);
    int lastScoreTick = 0;
    unsigned art = 0;
    int seen = 0;
    for(int i=0;i<18000;i++) {
        double nearest = 10;
        for(int k=0;k<GateCount;k++) {
            Gate a=c.gates[k];
            if(!a.gap) continue;
            assert(a.center-a.gap/2 >= -.520001 && a.center+a.gap/2 <= .720001);
            if(a.x > 1.2 && (c.stage==1 || a.gap<.41)) {
                assert(c.stage==1 ? a.gap==.45 : a.gap>=.3 && a.gap<.4);
            }
            double distance=fabs(a.x+.24);
            if(distance<nearest) {
                nearest=distance;
                c.motion.state.y=a.center;
            }
            if(!a.passed && a.x>=-.240000001 && a.x<-.24+.4/60-1e-9) {
                assert(a.top!=a.bottom);
                art |= (1u<<a.top) | (1u<<a.bottom);
                if(++seen%2==0) { assert(art==15); art=0; }
            }
        }
        c.motion.state.velocity=0;
        int old=c.score;
        courseAdvance(&c,1./60);
        assert(c.phase==CoursePlaying);
        assert(c.stage==(c.score<10?1:2));
        if(c.score!=old) {
            int interval=i+1-lastScoreTick;
            if(c.score==1) assert(interval==382);
            else if(c.score<=10) assert(interval==135);
            else if(c.score==11) assert(interval==277);
            else assert(interval==90);
            lastScoreTick=i+1;
        }
    }
    assert(c.score>180 && seen==c.score);
    for(int i=0;i<20 && c.phase==CoursePlaying;i++) courseAdvance(&c,.25);
    assert(c.phase==CourseOver);
    courseTap(&c);
    assert(c.stage==1 && !c.score && !c.generated);
    puts("course passed");
}
