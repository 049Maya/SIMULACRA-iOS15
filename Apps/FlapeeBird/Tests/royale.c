#include "Motion.h"
#include <assert.h>
#include <math.h>
#include <stdio.h>

static void run(int best, int celebrated) {
    Course c = royaleStart(42,best,celebrated);
    courseTap(&c);
    assert(actionPrice(&c,0)==20 && actionPrice(&c,1)==10);
    advancePrice(&c,0);
    advancePrice(&c,1);
    advancePrice(&c,1);
    int peak=0, last=0;
    for(int tick=1;tick<30000 && !c.won;tick++){
        double nearest=10;
        int active=0;
        for(int i=0;i<GateCount;i++){
            Gate g=c.gates[i];
            if(!g.gap) continue;
            active++;
            assert(g.center-g.gap/2>=-.520001 && g.center+g.gap/2<=.720001);
            if(!g.passed){
                if(c.stage==1) assert(g.gap>=.5 && g.gap<=.6);
                if(c.stage==2) assert(g.gap>=.3 && g.gap<=.5);
                if(c.stage==3) assert(g.gap==.35);
            }
            if(fabs(g.x+.24)<nearest){
                nearest=fabs(g.x+.24);
                c.motion.state.y=g.center;
            }
        }
        if(active>peak) peak=active;
        c.motion.state.velocity=0;
        int old=c.score;
        courseAdvance(&c,1./60);
        assert(c.phase==CoursePlaying || c.won);
        assert(c.stage==(c.score<5?1:c.score<15?2:3));
        assert(c.stage==3 || c.generated<=(c.stage==1?5:10));
        assert(actionPrice(&c,0)==40 && actionPrice(&c,1)==40);
        if(c.score!=old){
            assert(c.score==old+1);
            int expected=c.score==1?382:c.score<=5?135:c.score==6?277:c.score<=15?90:c.score==16?232:45;
            // The original seed-42 course crosses gate 515 one tick early.
            if(c.score==515) expected--;
            assert(tick-last==expected);
            last=tick;
        }
    }
    if(celebrated){
        assert(!c.won && c.score>500 && c.phase==CoursePlaying && !c.ability);
        int final=c.score;
        c.motion.state.y=-.6;
        c.motion.state.velocity=-1;
        courseAdvance(&c,1./60);
        assert(c.phase==CourseChance);
        courseDie(&c);
        assert(c.phase==CourseOver && !c.won && c.score==final);
        printf("endless through %d passed\n",final);
        return;
    }
    assert(peak>=5 && peak<GateCount && c.won && c.score==(best>34?best:34)+1);
    int wonScore=c.score; uint64_t before=c.motion.state.ticks;
    for(int i=0;i<480;i++) courseAutopilot(&c,1./60);
    assert(c.score==wonScore && c.won && c.phase==CourseOver && c.motion.state.ticks==before+480);
    for(int i=0;i<10;i++) advancePrice(&c,0);
    assert(actionPrice(&c,0)==100 && actionPrice(&c,1)==40);
    courseTap(&c);
    assert(c.celebrated && !c.won && actionPrice(&c,0)==20);
    printf("prior %d peak %d passed\n",best,peak);
}
int main(void){
    const int expected[3][2][7]={
        {{20,40,60,100,100,100,100},{10,20,40,60,80,100,100}},
        {{30,40,60,100,100,100,100},{20,40,60,80,100,100,100}},
        {{40,60,100,100,100,100,100},{40,60,80,100,100,100,100}}
    };
    for(int stage=1;stage<=3;stage++){
        Course prices=royaleStart(42,0,0);
        prices.stage=stage;
        for(int a=0;a<2;a++) for(int i=0;i<7;i++){
            assert(actionPrice(&prices,a)==expected[stage-1][a][i]);
            advancePrice(&prices,a);
        }
    }
    run(0,0); run(34,0); run(200,0); run(200,1);
    Course c=royaleStart(1,0,0);
    courseTap(&c);
    c.gates[0]=(Gate){.x=-.2,.center=-.4,.gap=.35};
    for(int i=0;i<3;i++) courseAdvance(&c,1./60);
    assert(c.phase==CoursePlaying);
    courseAdvance(&c,1./60);
    assert(c.phase==CourseChance);
}
