
user/_uthread:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <thread_init>:
struct thread *current_thread;
extern void thread_switch(struct context *old, struct context *new);

void
thread_init(void)
{
   0:	1141                	addi	sp,sp,-16
   2:	e406                	sd	ra,8(sp)
   4:	e022                	sd	s0,0(sp)
   6:	0800                	addi	s0,sp,16
  /* main() is thread 0: it will run first */
  current_thread = &all_thread[0];
   8:	00002797          	auipc	a5,0x2
   c:	02878793          	addi	a5,a5,40 # 2030 <all_thread>
  10:	00002717          	auipc	a4,0x2
  14:	00f73423          	sd	a5,8(a4) # 2018 <current_thread>
  current_thread->state = RUNNING;
  18:	4785                	li	a5,1
  1a:	00004717          	auipc	a4,0x4
  1e:	08f72323          	sw	a5,134(a4) # 40a0 <all_thread+0x2070>
}
  22:	60a2                	ld	ra,8(sp)
  24:	6402                	ld	s0,0(sp)
  26:	0141                	addi	sp,sp,16
  28:	8082                	ret

000000000000002a <thread_schedule>:

void
thread_schedule(void)
{
  2a:	1141                	addi	sp,sp,-16
  2c:	e406                	sd	ra,8(sp)
  2e:	e022                	sd	s0,0(sp)
  30:	0800                	addi	s0,sp,16
  struct thread *t, *next_thread;

  /* find another runnable thread, round robin */
  next_thread = 0;
  t = current_thread + 1;
  32:	00002517          	auipc	a0,0x2
  36:	fe653503          	ld	a0,-26(a0) # 2018 <current_thread>
  3a:	6589                	lui	a1,0x2
  3c:	08058593          	addi	a1,a1,128 # 2080 <all_thread+0x50>
  40:	95aa                	add	a1,a1,a0
  42:	4791                	li	a5,4
  for(int i = 0; i < MAX_THREAD; i++){
    if(t >= all_thread + MAX_THREAD)
  44:	0000a897          	auipc	a7,0xa
  48:	1ec88893          	addi	a7,a7,492 # a230 <base>
      t = all_thread;
    if(t->state == RUNNABLE) {
  4c:	6809                	lui	a6,0x2
  4e:	4609                	li	a2,2
      next_thread = t;
      break;
    }
    t = t + 1;
  50:	08080693          	addi	a3,a6,128 # 2080 <all_thread+0x50>
  54:	a809                	j	66 <thread_schedule+0x3c>
    if(t->state == RUNNABLE) {
  56:	01058733          	add	a4,a1,a6
  5a:	5b38                	lw	a4,112(a4)
  5c:	02c70563          	beq	a4,a2,86 <thread_schedule+0x5c>
    t = t + 1;
  60:	95b6                	add	a1,a1,a3
  for(int i = 0; i < MAX_THREAD; i++){
  62:	37fd                	addiw	a5,a5,-1
  64:	cb81                	beqz	a5,74 <thread_schedule+0x4a>
    if(t >= all_thread + MAX_THREAD)
  66:	ff15e8e3          	bltu	a1,a7,56 <thread_schedule+0x2c>
      t = all_thread;
  6a:	00002597          	auipc	a1,0x2
  6e:	fc658593          	addi	a1,a1,-58 # 2030 <all_thread>
  72:	b7d5                	j	56 <thread_schedule+0x2c>
  }

  if (next_thread == 0) {
    printf("thread_schedule: no runnable threads\n");
  74:	00001517          	auipc	a0,0x1
  78:	c8c50513          	addi	a0,a0,-884 # d00 <malloc+0x100>
  7c:	2c9000ef          	jal	b44 <printf>
    exit(-1);
  80:	557d                	li	a0,-1
  82:	644000ef          	jal	6c6 <exit>
  }

  if (current_thread != next_thread) {         /* switch threads?  */
  86:	00b50c63          	beq	a0,a1,9e <thread_schedule+0x74>
    next_thread->state = RUNNING;
  8a:	6789                	lui	a5,0x2
  8c:	97ae                	add	a5,a5,a1
  8e:	4705                	li	a4,1
  90:	dbb8                	sw	a4,112(a5)
    t = current_thread;
    current_thread = next_thread;
  92:	00002797          	auipc	a5,0x2
  96:	f8b7b323          	sd	a1,-122(a5) # 2018 <current_thread>
    thread_switch(&t->ctx, &next_thread->ctx);
  9a:	30c000ef          	jal	3a6 <thread_switch>
  }
}
  9e:	60a2                	ld	ra,8(sp)
  a0:	6402                	ld	s0,0(sp)
  a2:	0141                	addi	sp,sp,16
  a4:	8082                	ret

00000000000000a6 <thread_create>:

void
thread_create(void (*func)())
{
  a6:	1141                	addi	sp,sp,-16
  a8:	e406                	sd	ra,8(sp)
  aa:	e022                	sd	s0,0(sp)
  ac:	0800                	addi	s0,sp,16
  struct thread *t;

  for (t = all_thread; t < all_thread + MAX_THREAD; t++) {
  ae:	00004797          	auipc	a5,0x4
  b2:	00278793          	addi	a5,a5,2 # 40b0 <all_thread+0x2080>
  b6:	0000c597          	auipc	a1,0xc
  ba:	1fa58593          	addi	a1,a1,506 # c2b0 <base+0x2080>
  be:	6609                	lui	a2,0x2
  c0:	08060613          	addi	a2,a2,128 # 2080 <all_thread+0x50>
    if (t->state == FREE) break;
  c4:	873e                	mv	a4,a5
  c6:	ff07a683          	lw	a3,-16(a5)
  ca:	c295                	beqz	a3,ee <thread_create+0x48>
  for (t = all_thread; t < all_thread + MAX_THREAD; t++) {
  cc:	97b2                	add	a5,a5,a2
  ce:	feb79be3          	bne	a5,a1,c4 <thread_create+0x1e>
  }
  t->state = RUNNABLE;
  d2:	6789                	lui	a5,0x2
  d4:	97ba                	add	a5,a5,a4
  d6:	4689                	li	a3,2
  d8:	dbb4                	sw	a3,112(a5)
  t->ctx.ra = (uint64)func;
  da:	e308                	sd	a0,0(a4)
  t->ctx.sp = (uint64)(t->stack + STACK_SIZE);
  dc:	6789                	lui	a5,0x2
  de:	07078793          	addi	a5,a5,112 # 2070 <all_thread+0x40>
  e2:	97ba                	add	a5,a5,a4
  e4:	e71c                	sd	a5,8(a4)
}
  e6:	60a2                	ld	ra,8(sp)
  e8:	6402                	ld	s0,0(sp)
  ea:	0141                	addi	sp,sp,16
  ec:	8082                	ret
  ee:	7779                	lui	a4,0xffffe
  f0:	f8070713          	addi	a4,a4,-128 # ffffffffffffdf80 <base+0xffffffffffff3d50>
  f4:	973e                	add	a4,a4,a5
  f6:	bff1                	j	d2 <thread_create+0x2c>

00000000000000f8 <thread_yield>:

void
thread_yield(void)
{
  f8:	1141                	addi	sp,sp,-16
  fa:	e406                	sd	ra,8(sp)
  fc:	e022                	sd	s0,0(sp)
  fe:	0800                	addi	s0,sp,16
  current_thread->state = RUNNABLE;
 100:	00002797          	auipc	a5,0x2
 104:	f187b783          	ld	a5,-232(a5) # 2018 <current_thread>
 108:	6709                	lui	a4,0x2
 10a:	97ba                	add	a5,a5,a4
 10c:	4709                	li	a4,2
 10e:	dbb8                	sw	a4,112(a5)
  thread_schedule();
 110:	f1bff0ef          	jal	2a <thread_schedule>
}
 114:	60a2                	ld	ra,8(sp)
 116:	6402                	ld	s0,0(sp)
 118:	0141                	addi	sp,sp,16
 11a:	8082                	ret

000000000000011c <thread_a>:
volatile int a_started, b_started, c_started;
volatile int a_n, b_n, c_n;

void
thread_a(void)
{
 11c:	7179                	addi	sp,sp,-48
 11e:	f406                	sd	ra,40(sp)
 120:	f022                	sd	s0,32(sp)
 122:	ec26                	sd	s1,24(sp)
 124:	e84a                	sd	s2,16(sp)
 126:	e44e                	sd	s3,8(sp)
 128:	e052                	sd	s4,0(sp)
 12a:	1800                	addi	s0,sp,48
  int i;
  printf("thread_a started\n");
 12c:	00001517          	auipc	a0,0x1
 130:	bfc50513          	addi	a0,a0,-1028 # d28 <malloc+0x128>
 134:	211000ef          	jal	b44 <printf>
  a_started = 1;
 138:	4785                	li	a5,1
 13a:	00002717          	auipc	a4,0x2
 13e:	ecf72d23          	sw	a5,-294(a4) # 2014 <a_started>
  while(b_started == 0 || c_started == 0)
 142:	00002497          	auipc	s1,0x2
 146:	ece48493          	addi	s1,s1,-306 # 2010 <b_started>
 14a:	00002917          	auipc	s2,0x2
 14e:	ec290913          	addi	s2,s2,-318 # 200c <c_started>
 152:	a019                	j	158 <thread_a+0x3c>
    thread_yield();
 154:	fa5ff0ef          	jal	f8 <thread_yield>
  while(b_started == 0 || c_started == 0)
 158:	409c                	lw	a5,0(s1)
 15a:	dfed                	beqz	a5,154 <thread_a+0x38>
 15c:	00092783          	lw	a5,0(s2)
 160:	dbf5                	beqz	a5,154 <thread_a+0x38>

  for (i = 0; i < 100; i++) {
 162:	4481                	li	s1,0
    printf("thread_a %d\n", i);
 164:	00001a17          	auipc	s4,0x1
 168:	bdca0a13          	addi	s4,s4,-1060 # d40 <malloc+0x140>
    a_n += 1;
 16c:	00002917          	auipc	s2,0x2
 170:	e9c90913          	addi	s2,s2,-356 # 2008 <a_n>
  for (i = 0; i < 100; i++) {
 174:	06400993          	li	s3,100
    printf("thread_a %d\n", i);
 178:	85a6                	mv	a1,s1
 17a:	8552                	mv	a0,s4
 17c:	1c9000ef          	jal	b44 <printf>
    a_n += 1;
 180:	00092783          	lw	a5,0(s2)
 184:	2785                	addiw	a5,a5,1
 186:	00f92023          	sw	a5,0(s2)
    thread_yield();
 18a:	f6fff0ef          	jal	f8 <thread_yield>
  for (i = 0; i < 100; i++) {
 18e:	2485                	addiw	s1,s1,1
 190:	ff3494e3          	bne	s1,s3,178 <thread_a+0x5c>
  }
  printf("thread_a: exit after %d\n", a_n);
 194:	00002597          	auipc	a1,0x2
 198:	e745a583          	lw	a1,-396(a1) # 2008 <a_n>
 19c:	00001517          	auipc	a0,0x1
 1a0:	bb450513          	addi	a0,a0,-1100 # d50 <malloc+0x150>
 1a4:	1a1000ef          	jal	b44 <printf>

  current_thread->state = FREE;
 1a8:	00002797          	auipc	a5,0x2
 1ac:	e707b783          	ld	a5,-400(a5) # 2018 <current_thread>
 1b0:	6709                	lui	a4,0x2
 1b2:	97ba                	add	a5,a5,a4
 1b4:	0607a823          	sw	zero,112(a5)
  thread_schedule();
 1b8:	e73ff0ef          	jal	2a <thread_schedule>
}
 1bc:	70a2                	ld	ra,40(sp)
 1be:	7402                	ld	s0,32(sp)
 1c0:	64e2                	ld	s1,24(sp)
 1c2:	6942                	ld	s2,16(sp)
 1c4:	69a2                	ld	s3,8(sp)
 1c6:	6a02                	ld	s4,0(sp)
 1c8:	6145                	addi	sp,sp,48
 1ca:	8082                	ret

00000000000001cc <thread_b>:

void
thread_b(void)
{
 1cc:	7179                	addi	sp,sp,-48
 1ce:	f406                	sd	ra,40(sp)
 1d0:	f022                	sd	s0,32(sp)
 1d2:	ec26                	sd	s1,24(sp)
 1d4:	e84a                	sd	s2,16(sp)
 1d6:	e44e                	sd	s3,8(sp)
 1d8:	e052                	sd	s4,0(sp)
 1da:	1800                	addi	s0,sp,48
  int i;
  printf("thread_b started\n");
 1dc:	00001517          	auipc	a0,0x1
 1e0:	b9450513          	addi	a0,a0,-1132 # d70 <malloc+0x170>
 1e4:	161000ef          	jal	b44 <printf>
  b_started = 1;
 1e8:	4785                	li	a5,1
 1ea:	00002717          	auipc	a4,0x2
 1ee:	e2f72323          	sw	a5,-474(a4) # 2010 <b_started>
  while(a_started == 0 || c_started == 0)
 1f2:	00002497          	auipc	s1,0x2
 1f6:	e2248493          	addi	s1,s1,-478 # 2014 <a_started>
 1fa:	00002917          	auipc	s2,0x2
 1fe:	e1290913          	addi	s2,s2,-494 # 200c <c_started>
 202:	a019                	j	208 <thread_b+0x3c>
    thread_yield();
 204:	ef5ff0ef          	jal	f8 <thread_yield>
  while(a_started == 0 || c_started == 0)
 208:	409c                	lw	a5,0(s1)
 20a:	dfed                	beqz	a5,204 <thread_b+0x38>
 20c:	00092783          	lw	a5,0(s2)
 210:	dbf5                	beqz	a5,204 <thread_b+0x38>

  for (i = 0; i < 100; i++) {
 212:	4481                	li	s1,0
    printf("thread_b %d\n", i);
 214:	00001a17          	auipc	s4,0x1
 218:	b74a0a13          	addi	s4,s4,-1164 # d88 <malloc+0x188>
    b_n += 1;
 21c:	00002917          	auipc	s2,0x2
 220:	de890913          	addi	s2,s2,-536 # 2004 <b_n>
  for (i = 0; i < 100; i++) {
 224:	06400993          	li	s3,100
    printf("thread_b %d\n", i);
 228:	85a6                	mv	a1,s1
 22a:	8552                	mv	a0,s4
 22c:	119000ef          	jal	b44 <printf>
    b_n += 1;
 230:	00092783          	lw	a5,0(s2)
 234:	2785                	addiw	a5,a5,1
 236:	00f92023          	sw	a5,0(s2)
    thread_yield();
 23a:	ebfff0ef          	jal	f8 <thread_yield>
  for (i = 0; i < 100; i++) {
 23e:	2485                	addiw	s1,s1,1
 240:	ff3494e3          	bne	s1,s3,228 <thread_b+0x5c>
  }
  printf("thread_b: exit after %d\n", b_n);
 244:	00002597          	auipc	a1,0x2
 248:	dc05a583          	lw	a1,-576(a1) # 2004 <b_n>
 24c:	00001517          	auipc	a0,0x1
 250:	b4c50513          	addi	a0,a0,-1204 # d98 <malloc+0x198>
 254:	0f1000ef          	jal	b44 <printf>

  current_thread->state = FREE;
 258:	00002797          	auipc	a5,0x2
 25c:	dc07b783          	ld	a5,-576(a5) # 2018 <current_thread>
 260:	6709                	lui	a4,0x2
 262:	97ba                	add	a5,a5,a4
 264:	0607a823          	sw	zero,112(a5)
  thread_schedule();
 268:	dc3ff0ef          	jal	2a <thread_schedule>
}
 26c:	70a2                	ld	ra,40(sp)
 26e:	7402                	ld	s0,32(sp)
 270:	64e2                	ld	s1,24(sp)
 272:	6942                	ld	s2,16(sp)
 274:	69a2                	ld	s3,8(sp)
 276:	6a02                	ld	s4,0(sp)
 278:	6145                	addi	sp,sp,48
 27a:	8082                	ret

000000000000027c <thread_c>:

void
thread_c(void)
{
 27c:	7179                	addi	sp,sp,-48
 27e:	f406                	sd	ra,40(sp)
 280:	f022                	sd	s0,32(sp)
 282:	ec26                	sd	s1,24(sp)
 284:	e84a                	sd	s2,16(sp)
 286:	e44e                	sd	s3,8(sp)
 288:	e052                	sd	s4,0(sp)
 28a:	1800                	addi	s0,sp,48
  int i;
  printf("thread_c started\n");
 28c:	00001517          	auipc	a0,0x1
 290:	b2c50513          	addi	a0,a0,-1236 # db8 <malloc+0x1b8>
 294:	0b1000ef          	jal	b44 <printf>
  c_started = 1;
 298:	4785                	li	a5,1
 29a:	00002717          	auipc	a4,0x2
 29e:	d6f72923          	sw	a5,-654(a4) # 200c <c_started>
  while(a_started == 0 || b_started == 0)
 2a2:	00002497          	auipc	s1,0x2
 2a6:	d7248493          	addi	s1,s1,-654 # 2014 <a_started>
 2aa:	00002917          	auipc	s2,0x2
 2ae:	d6690913          	addi	s2,s2,-666 # 2010 <b_started>
 2b2:	a019                	j	2b8 <thread_c+0x3c>
    thread_yield();
 2b4:	e45ff0ef          	jal	f8 <thread_yield>
  while(a_started == 0 || b_started == 0)
 2b8:	409c                	lw	a5,0(s1)
 2ba:	dfed                	beqz	a5,2b4 <thread_c+0x38>
 2bc:	00092783          	lw	a5,0(s2)
 2c0:	dbf5                	beqz	a5,2b4 <thread_c+0x38>

  for (i = 0; i < 100; i++) {
 2c2:	4481                	li	s1,0
    printf("thread_c %d\n", i);
 2c4:	00001a17          	auipc	s4,0x1
 2c8:	b0ca0a13          	addi	s4,s4,-1268 # dd0 <malloc+0x1d0>
    c_n += 1;
 2cc:	00002917          	auipc	s2,0x2
 2d0:	d3490913          	addi	s2,s2,-716 # 2000 <c_n>
  for (i = 0; i < 100; i++) {
 2d4:	06400993          	li	s3,100
    printf("thread_c %d\n", i);
 2d8:	85a6                	mv	a1,s1
 2da:	8552                	mv	a0,s4
 2dc:	069000ef          	jal	b44 <printf>
    c_n += 1;
 2e0:	00092783          	lw	a5,0(s2)
 2e4:	2785                	addiw	a5,a5,1
 2e6:	00f92023          	sw	a5,0(s2)
    thread_yield();
 2ea:	e0fff0ef          	jal	f8 <thread_yield>
  for (i = 0; i < 100; i++) {
 2ee:	2485                	addiw	s1,s1,1
 2f0:	ff3494e3          	bne	s1,s3,2d8 <thread_c+0x5c>
  }
  printf("thread_c: exit after %d\n", c_n);
 2f4:	00002597          	auipc	a1,0x2
 2f8:	d0c5a583          	lw	a1,-756(a1) # 2000 <c_n>
 2fc:	00001517          	auipc	a0,0x1
 300:	ae450513          	addi	a0,a0,-1308 # de0 <malloc+0x1e0>
 304:	041000ef          	jal	b44 <printf>

  current_thread->state = FREE;
 308:	00002797          	auipc	a5,0x2
 30c:	d107b783          	ld	a5,-752(a5) # 2018 <current_thread>
 310:	6709                	lui	a4,0x2
 312:	97ba                	add	a5,a5,a4
 314:	0607a823          	sw	zero,112(a5)
  thread_schedule();
 318:	d13ff0ef          	jal	2a <thread_schedule>
}
 31c:	70a2                	ld	ra,40(sp)
 31e:	7402                	ld	s0,32(sp)
 320:	64e2                	ld	s1,24(sp)
 322:	6942                	ld	s2,16(sp)
 324:	69a2                	ld	s3,8(sp)
 326:	6a02                	ld	s4,0(sp)
 328:	6145                	addi	sp,sp,48
 32a:	8082                	ret

000000000000032c <main>:

int
main(int argc, char *argv[])
{
 32c:	1141                	addi	sp,sp,-16
 32e:	e406                	sd	ra,8(sp)
 330:	e022                	sd	s0,0(sp)
 332:	0800                	addi	s0,sp,16
  a_started = b_started = c_started = 0;
 334:	00002797          	auipc	a5,0x2
 338:	cc07ac23          	sw	zero,-808(a5) # 200c <c_started>
 33c:	00002797          	auipc	a5,0x2
 340:	cc07aa23          	sw	zero,-812(a5) # 2010 <b_started>
 344:	00002797          	auipc	a5,0x2
 348:	cc07a823          	sw	zero,-816(a5) # 2014 <a_started>
  a_n = b_n = c_n = 0;
 34c:	00002797          	auipc	a5,0x2
 350:	ca07aa23          	sw	zero,-844(a5) # 2000 <c_n>
 354:	00002797          	auipc	a5,0x2
 358:	ca07a823          	sw	zero,-848(a5) # 2004 <b_n>
 35c:	00002797          	auipc	a5,0x2
 360:	ca07a623          	sw	zero,-852(a5) # 2008 <a_n>
  thread_init();
 364:	c9dff0ef          	jal	0 <thread_init>
  thread_create(thread_a);
 368:	00000517          	auipc	a0,0x0
 36c:	db450513          	addi	a0,a0,-588 # 11c <thread_a>
 370:	d37ff0ef          	jal	a6 <thread_create>
  thread_create(thread_b);
 374:	00000517          	auipc	a0,0x0
 378:	e5850513          	addi	a0,a0,-424 # 1cc <thread_b>
 37c:	d2bff0ef          	jal	a6 <thread_create>
  thread_create(thread_c);
 380:	00000517          	auipc	a0,0x0
 384:	efc50513          	addi	a0,a0,-260 # 27c <thread_c>
 388:	d1fff0ef          	jal	a6 <thread_create>
  current_thread->state = FREE; /* main is done: only a, b, c remain */
 38c:	00002797          	auipc	a5,0x2
 390:	c8c7b783          	ld	a5,-884(a5) # 2018 <current_thread>
 394:	6709                	lui	a4,0x2
 396:	97ba                	add	a5,a5,a4
 398:	0607a823          	sw	zero,112(a5)
  thread_schedule();
 39c:	c8fff0ef          	jal	2a <thread_schedule>
  exit(0);
 3a0:	4501                	li	a0,0
 3a2:	324000ef          	jal	6c6 <exit>

00000000000003a6 <thread_switch>:
 3a6:	00153023          	sd	ra,0(a0)
 3aa:	00253423          	sd	sp,8(a0)
 3ae:	e900                	sd	s0,16(a0)
 3b0:	ed04                	sd	s1,24(a0)
 3b2:	03253023          	sd	s2,32(a0)
 3b6:	03353423          	sd	s3,40(a0)
 3ba:	03453823          	sd	s4,48(a0)
 3be:	03553c23          	sd	s5,56(a0)
 3c2:	05653023          	sd	s6,64(a0)
 3c6:	05753423          	sd	s7,72(a0)
 3ca:	05853823          	sd	s8,80(a0)
 3ce:	05953c23          	sd	s9,88(a0)
 3d2:	07a53023          	sd	s10,96(a0)
 3d6:	07b53423          	sd	s11,104(a0)
 3da:	0005b083          	ld	ra,0(a1)
 3de:	0085b103          	ld	sp,8(a1)
 3e2:	6980                	ld	s0,16(a1)
 3e4:	6d84                	ld	s1,24(a1)
 3e6:	0205b903          	ld	s2,32(a1)
 3ea:	0285b983          	ld	s3,40(a1)
 3ee:	0305ba03          	ld	s4,48(a1)
 3f2:	0385ba83          	ld	s5,56(a1)
 3f6:	0405bb03          	ld	s6,64(a1)
 3fa:	0485bb83          	ld	s7,72(a1)
 3fe:	0505bc03          	ld	s8,80(a1)
 402:	0585bc83          	ld	s9,88(a1)
 406:	0605bd03          	ld	s10,96(a1)
 40a:	0685bd83          	ld	s11,104(a1)
 40e:	8082                	ret

0000000000000410 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 410:	1141                	addi	sp,sp,-16
 412:	e406                	sd	ra,8(sp)
 414:	e022                	sd	s0,0(sp)
 416:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 418:	f15ff0ef          	jal	32c <main>
  exit(r);
 41c:	2aa000ef          	jal	6c6 <exit>

0000000000000420 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
 420:	1141                	addi	sp,sp,-16
 422:	e406                	sd	ra,8(sp)
 424:	e022                	sd	s0,0(sp)
 426:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
 428:	87aa                	mv	a5,a0
 42a:	0585                	addi	a1,a1,1
 42c:	0785                	addi	a5,a5,1
 42e:	fff5c703          	lbu	a4,-1(a1)
 432:	fee78fa3          	sb	a4,-1(a5)
 436:	fb75                	bnez	a4,42a <strcpy+0xa>
    ;
  return os;
}
 438:	60a2                	ld	ra,8(sp)
 43a:	6402                	ld	s0,0(sp)
 43c:	0141                	addi	sp,sp,16
 43e:	8082                	ret

0000000000000440 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 440:	1141                	addi	sp,sp,-16
 442:	e406                	sd	ra,8(sp)
 444:	e022                	sd	s0,0(sp)
 446:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
 448:	00054783          	lbu	a5,0(a0)
 44c:	cb91                	beqz	a5,460 <strcmp+0x20>
 44e:	0005c703          	lbu	a4,0(a1)
 452:	00f71763          	bne	a4,a5,460 <strcmp+0x20>
    p++, q++;
 456:	0505                	addi	a0,a0,1
 458:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
 45a:	00054783          	lbu	a5,0(a0)
 45e:	fbe5                	bnez	a5,44e <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 460:	0005c503          	lbu	a0,0(a1)
}
 464:	40a7853b          	subw	a0,a5,a0
 468:	60a2                	ld	ra,8(sp)
 46a:	6402                	ld	s0,0(sp)
 46c:	0141                	addi	sp,sp,16
 46e:	8082                	ret

0000000000000470 <strlen>:

uint
strlen(const char *s)
{
 470:	1141                	addi	sp,sp,-16
 472:	e406                	sd	ra,8(sp)
 474:	e022                	sd	s0,0(sp)
 476:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
 478:	00054783          	lbu	a5,0(a0)
 47c:	cf91                	beqz	a5,498 <strlen+0x28>
 47e:	00150793          	addi	a5,a0,1
 482:	86be                	mv	a3,a5
 484:	0785                	addi	a5,a5,1
 486:	fff7c703          	lbu	a4,-1(a5)
 48a:	ff65                	bnez	a4,482 <strlen+0x12>
 48c:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 490:	60a2                	ld	ra,8(sp)
 492:	6402                	ld	s0,0(sp)
 494:	0141                	addi	sp,sp,16
 496:	8082                	ret
  for (n = 0; s[n]; n++)
 498:	4501                	li	a0,0
 49a:	bfdd                	j	490 <strlen+0x20>

000000000000049c <memset>:

void *
memset(void *dst, int c, uint n)
{
 49c:	1141                	addi	sp,sp,-16
 49e:	e406                	sd	ra,8(sp)
 4a0:	e022                	sd	s0,0(sp)
 4a2:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
 4a4:	ca19                	beqz	a2,4ba <memset+0x1e>
 4a6:	87aa                	mv	a5,a0
 4a8:	1602                	slli	a2,a2,0x20
 4aa:	9201                	srli	a2,a2,0x20
 4ac:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 4b0:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
 4b4:	0785                	addi	a5,a5,1
 4b6:	fee79de3          	bne	a5,a4,4b0 <memset+0x14>
  }
  return dst;
}
 4ba:	60a2                	ld	ra,8(sp)
 4bc:	6402                	ld	s0,0(sp)
 4be:	0141                	addi	sp,sp,16
 4c0:	8082                	ret

00000000000004c2 <strchr>:

char *
strchr(const char *s, char c)
{
 4c2:	1141                	addi	sp,sp,-16
 4c4:	e406                	sd	ra,8(sp)
 4c6:	e022                	sd	s0,0(sp)
 4c8:	0800                	addi	s0,sp,16
  for (; *s; s++)
 4ca:	00054783          	lbu	a5,0(a0)
 4ce:	c799                	beqz	a5,4dc <strchr+0x1a>
    if (*s == c)
 4d0:	00f58763          	beq	a1,a5,4de <strchr+0x1c>
  for (; *s; s++)
 4d4:	0505                	addi	a0,a0,1
 4d6:	00054783          	lbu	a5,0(a0)
 4da:	fbfd                	bnez	a5,4d0 <strchr+0xe>
      return (char *)s;
  return 0;
 4dc:	4501                	li	a0,0
}
 4de:	60a2                	ld	ra,8(sp)
 4e0:	6402                	ld	s0,0(sp)
 4e2:	0141                	addi	sp,sp,16
 4e4:	8082                	ret

00000000000004e6 <gets>:

char *
gets(char *buf, int max)
{
 4e6:	711d                	addi	sp,sp,-96
 4e8:	ec86                	sd	ra,88(sp)
 4ea:	e8a2                	sd	s0,80(sp)
 4ec:	e4a6                	sd	s1,72(sp)
 4ee:	e0ca                	sd	s2,64(sp)
 4f0:	fc4e                	sd	s3,56(sp)
 4f2:	f852                	sd	s4,48(sp)
 4f4:	f456                	sd	s5,40(sp)
 4f6:	f05a                	sd	s6,32(sp)
 4f8:	ec5e                	sd	s7,24(sp)
 4fa:	e862                	sd	s8,16(sp)
 4fc:	1080                	addi	s0,sp,96
 4fe:	8baa                	mv	s7,a0
 500:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
 502:	892a                	mv	s2,a0
 504:	4481                	li	s1,0
    cc = read(0, &c, 1);
 506:	faf40b13          	addi	s6,s0,-81
 50a:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
 50c:	8c26                	mv	s8,s1
 50e:	0014899b          	addiw	s3,s1,1
 512:	84ce                	mv	s1,s3
 514:	0349d863          	bge	s3,s4,544 <gets+0x5e>
    cc = read(0, &c, 1);
 518:	8656                	mv	a2,s5
 51a:	85da                	mv	a1,s6
 51c:	4501                	li	a0,0
 51e:	1c0000ef          	jal	6de <read>
    if (cc < 1)
 522:	02a05163          	blez	a0,544 <gets+0x5e>
      break;
    buf[i++] = c;
 526:	faf44783          	lbu	a5,-81(s0)
 52a:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
 52e:	0905                	addi	s2,s2,1
 530:	ff678713          	addi	a4,a5,-10
 534:	00173713          	seqz	a4,a4
 538:	17cd                	addi	a5,a5,-13
 53a:	0017b793          	seqz	a5,a5
 53e:	8fd9                	or	a5,a5,a4
 540:	d7f1                	beqz	a5,50c <gets+0x26>
    buf[i++] = c;
 542:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 544:	9c5e                	add	s8,s8,s7
 546:	000c0023          	sb	zero,0(s8)
  return buf;
}
 54a:	855e                	mv	a0,s7
 54c:	60e6                	ld	ra,88(sp)
 54e:	6446                	ld	s0,80(sp)
 550:	64a6                	ld	s1,72(sp)
 552:	6906                	ld	s2,64(sp)
 554:	79e2                	ld	s3,56(sp)
 556:	7a42                	ld	s4,48(sp)
 558:	7aa2                	ld	s5,40(sp)
 55a:	7b02                	ld	s6,32(sp)
 55c:	6be2                	ld	s7,24(sp)
 55e:	6c42                	ld	s8,16(sp)
 560:	6125                	addi	sp,sp,96
 562:	8082                	ret

0000000000000564 <stat>:

int
stat(const char *n, struct stat *st)
{
 564:	1101                	addi	sp,sp,-32
 566:	ec06                	sd	ra,24(sp)
 568:	e822                	sd	s0,16(sp)
 56a:	e04a                	sd	s2,0(sp)
 56c:	1000                	addi	s0,sp,32
 56e:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 570:	4581                	li	a1,0
 572:	194000ef          	jal	706 <open>
  if (fd < 0)
 576:	02054263          	bltz	a0,59a <stat+0x36>
 57a:	e426                	sd	s1,8(sp)
 57c:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 57e:	85ca                	mv	a1,s2
 580:	19e000ef          	jal	71e <fstat>
 584:	892a                	mv	s2,a0
  close(fd);
 586:	8526                	mv	a0,s1
 588:	166000ef          	jal	6ee <close>
  return r;
 58c:	64a2                	ld	s1,8(sp)
}
 58e:	854a                	mv	a0,s2
 590:	60e2                	ld	ra,24(sp)
 592:	6442                	ld	s0,16(sp)
 594:	6902                	ld	s2,0(sp)
 596:	6105                	addi	sp,sp,32
 598:	8082                	ret
    return -1;
 59a:	57fd                	li	a5,-1
 59c:	893e                	mv	s2,a5
 59e:	bfc5                	j	58e <stat+0x2a>

00000000000005a0 <atoi>:

int
atoi(const char *s)
{
 5a0:	1141                	addi	sp,sp,-16
 5a2:	e406                	sd	ra,8(sp)
 5a4:	e022                	sd	s0,0(sp)
 5a6:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
 5a8:	00054683          	lbu	a3,0(a0)
 5ac:	fd06879b          	addiw	a5,a3,-48
 5b0:	0ff7f793          	zext.b	a5,a5
 5b4:	4625                	li	a2,9
 5b6:	02f66963          	bltu	a2,a5,5e8 <atoi+0x48>
 5ba:	872a                	mv	a4,a0
  n = 0;
 5bc:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
 5be:	0705                	addi	a4,a4,1 # 2001 <c_n+0x1>
 5c0:	0025179b          	slliw	a5,a0,0x2
 5c4:	9fa9                	addw	a5,a5,a0
 5c6:	0017979b          	slliw	a5,a5,0x1
 5ca:	9fb5                	addw	a5,a5,a3
 5cc:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
 5d0:	00074683          	lbu	a3,0(a4)
 5d4:	fd06879b          	addiw	a5,a3,-48
 5d8:	0ff7f793          	zext.b	a5,a5
 5dc:	fef671e3          	bgeu	a2,a5,5be <atoi+0x1e>
  return n;
}
 5e0:	60a2                	ld	ra,8(sp)
 5e2:	6402                	ld	s0,0(sp)
 5e4:	0141                	addi	sp,sp,16
 5e6:	8082                	ret
  n = 0;
 5e8:	4501                	li	a0,0
 5ea:	bfdd                	j	5e0 <atoi+0x40>

00000000000005ec <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
 5ec:	1141                	addi	sp,sp,-16
 5ee:	e406                	sd	ra,8(sp)
 5f0:	e022                	sd	s0,0(sp)
 5f2:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 5f4:	02b57563          	bgeu	a0,a1,61e <memmove+0x32>
    while (n-- > 0)
 5f8:	00c05f63          	blez	a2,616 <memmove+0x2a>
 5fc:	1602                	slli	a2,a2,0x20
 5fe:	9201                	srli	a2,a2,0x20
 600:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 604:	872a                	mv	a4,a0
      *dst++ = *src++;
 606:	0585                	addi	a1,a1,1
 608:	0705                	addi	a4,a4,1
 60a:	fff5c683          	lbu	a3,-1(a1)
 60e:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
 612:	fee79ae3          	bne	a5,a4,606 <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 616:	60a2                	ld	ra,8(sp)
 618:	6402                	ld	s0,0(sp)
 61a:	0141                	addi	sp,sp,16
 61c:	8082                	ret
    while (n-- > 0)
 61e:	fec05ce3          	blez	a2,616 <memmove+0x2a>
    dst += n;
 622:	00c50733          	add	a4,a0,a2
    src += n;
 626:	95b2                	add	a1,a1,a2
 628:	fff6079b          	addiw	a5,a2,-1
 62c:	1782                	slli	a5,a5,0x20
 62e:	9381                	srli	a5,a5,0x20
 630:	fff7c793          	not	a5,a5
 634:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 636:	15fd                	addi	a1,a1,-1
 638:	177d                	addi	a4,a4,-1
 63a:	0005c683          	lbu	a3,0(a1)
 63e:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
 642:	fef71ae3          	bne	a4,a5,636 <memmove+0x4a>
 646:	bfc1                	j	616 <memmove+0x2a>

0000000000000648 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 648:	1141                	addi	sp,sp,-16
 64a:	e406                	sd	ra,8(sp)
 64c:	e022                	sd	s0,0(sp)
 64e:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 650:	ce19                	beqz	a2,66e <memcmp+0x26>
 652:	1602                	slli	a2,a2,0x20
 654:	9201                	srli	a2,a2,0x20
 656:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 65a:	00054783          	lbu	a5,0(a0)
 65e:	0005c703          	lbu	a4,0(a1)
 662:	00e79b63          	bne	a5,a4,678 <memcmp+0x30>
      return *p1 - *p2;
    }
    p1++;
 666:	0505                	addi	a0,a0,1
    p2++;
 668:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 66a:	fed518e3          	bne	a0,a3,65a <memcmp+0x12>
  }
  return 0;
 66e:	4501                	li	a0,0
}
 670:	60a2                	ld	ra,8(sp)
 672:	6402                	ld	s0,0(sp)
 674:	0141                	addi	sp,sp,16
 676:	8082                	ret
      return *p1 - *p2;
 678:	40e7853b          	subw	a0,a5,a4
 67c:	bfd5                	j	670 <memcmp+0x28>

000000000000067e <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 67e:	1141                	addi	sp,sp,-16
 680:	e406                	sd	ra,8(sp)
 682:	e022                	sd	s0,0(sp)
 684:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 686:	f67ff0ef          	jal	5ec <memmove>
}
 68a:	60a2                	ld	ra,8(sp)
 68c:	6402                	ld	s0,0(sp)
 68e:	0141                	addi	sp,sp,16
 690:	8082                	ret

0000000000000692 <sbrk>:

char *
sbrk(int n)
{
 692:	1141                	addi	sp,sp,-16
 694:	e406                	sd	ra,8(sp)
 696:	e022                	sd	s0,0(sp)
 698:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 69a:	4585                	li	a1,1
 69c:	0b2000ef          	jal	74e <sys_sbrk>
}
 6a0:	60a2                	ld	ra,8(sp)
 6a2:	6402                	ld	s0,0(sp)
 6a4:	0141                	addi	sp,sp,16
 6a6:	8082                	ret

00000000000006a8 <sbrklazy>:

char *
sbrklazy(int n)
{
 6a8:	1141                	addi	sp,sp,-16
 6aa:	e406                	sd	ra,8(sp)
 6ac:	e022                	sd	s0,0(sp)
 6ae:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 6b0:	4589                	li	a1,2
 6b2:	09c000ef          	jal	74e <sys_sbrk>
}
 6b6:	60a2                	ld	ra,8(sp)
 6b8:	6402                	ld	s0,0(sp)
 6ba:	0141                	addi	sp,sp,16
 6bc:	8082                	ret

00000000000006be <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 6be:	4885                	li	a7,1
 ecall
 6c0:	00000073          	ecall
 ret
 6c4:	8082                	ret

00000000000006c6 <exit>:
.global exit
exit:
 li a7, SYS_exit
 6c6:	4889                	li	a7,2
 ecall
 6c8:	00000073          	ecall
 ret
 6cc:	8082                	ret

00000000000006ce <wait>:
.global wait
wait:
 li a7, SYS_wait
 6ce:	488d                	li	a7,3
 ecall
 6d0:	00000073          	ecall
 ret
 6d4:	8082                	ret

00000000000006d6 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 6d6:	4891                	li	a7,4
 ecall
 6d8:	00000073          	ecall
 ret
 6dc:	8082                	ret

00000000000006de <read>:
.global read
read:
 li a7, SYS_read
 6de:	4895                	li	a7,5
 ecall
 6e0:	00000073          	ecall
 ret
 6e4:	8082                	ret

00000000000006e6 <write>:
.global write
write:
 li a7, SYS_write
 6e6:	48c1                	li	a7,16
 ecall
 6e8:	00000073          	ecall
 ret
 6ec:	8082                	ret

00000000000006ee <close>:
.global close
close:
 li a7, SYS_close
 6ee:	48d5                	li	a7,21
 ecall
 6f0:	00000073          	ecall
 ret
 6f4:	8082                	ret

00000000000006f6 <kill>:
.global kill
kill:
 li a7, SYS_kill
 6f6:	4899                	li	a7,6
 ecall
 6f8:	00000073          	ecall
 ret
 6fc:	8082                	ret

00000000000006fe <exec>:
.global exec
exec:
 li a7, SYS_exec
 6fe:	489d                	li	a7,7
 ecall
 700:	00000073          	ecall
 ret
 704:	8082                	ret

0000000000000706 <open>:
.global open
open:
 li a7, SYS_open
 706:	48bd                	li	a7,15
 ecall
 708:	00000073          	ecall
 ret
 70c:	8082                	ret

000000000000070e <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 70e:	48c5                	li	a7,17
 ecall
 710:	00000073          	ecall
 ret
 714:	8082                	ret

0000000000000716 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 716:	48c9                	li	a7,18
 ecall
 718:	00000073          	ecall
 ret
 71c:	8082                	ret

000000000000071e <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 71e:	48a1                	li	a7,8
 ecall
 720:	00000073          	ecall
 ret
 724:	8082                	ret

0000000000000726 <link>:
.global link
link:
 li a7, SYS_link
 726:	48cd                	li	a7,19
 ecall
 728:	00000073          	ecall
 ret
 72c:	8082                	ret

000000000000072e <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 72e:	48d1                	li	a7,20
 ecall
 730:	00000073          	ecall
 ret
 734:	8082                	ret

0000000000000736 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 736:	48a5                	li	a7,9
 ecall
 738:	00000073          	ecall
 ret
 73c:	8082                	ret

000000000000073e <dup>:
.global dup
dup:
 li a7, SYS_dup
 73e:	48a9                	li	a7,10
 ecall
 740:	00000073          	ecall
 ret
 744:	8082                	ret

0000000000000746 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 746:	48ad                	li	a7,11
 ecall
 748:	00000073          	ecall
 ret
 74c:	8082                	ret

000000000000074e <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 74e:	48b1                	li	a7,12
 ecall
 750:	00000073          	ecall
 ret
 754:	8082                	ret

0000000000000756 <pause>:
.global pause
pause:
 li a7, SYS_pause
 756:	48b5                	li	a7,13
 ecall
 758:	00000073          	ecall
 ret
 75c:	8082                	ret

000000000000075e <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 75e:	48b9                	li	a7,14
 ecall
 760:	00000073          	ecall
 ret
 764:	8082                	ret

0000000000000766 <sync>:
.global sync
sync:
 li a7, SYS_sync
 766:	48d9                	li	a7,22
 ecall
 768:	00000073          	ecall
 ret
 76c:	8082                	ret

000000000000076e <trace>:
.global trace
trace:
 li a7, SYS_trace
 76e:	48dd                	li	a7,23
 ecall
 770:	00000073          	ecall
 ret
 774:	8082                	ret

0000000000000776 <sem_init>:
.global sem_init
sem_init:
 li a7, SYS_sem_init
 776:	48e1                	li	a7,24
 ecall
 778:	00000073          	ecall
 ret
 77c:	8082                	ret

000000000000077e <sem_down>:
.global sem_down
sem_down:
 li a7, SYS_sem_down
 77e:	48e5                	li	a7,25
 ecall
 780:	00000073          	ecall
 ret
 784:	8082                	ret

0000000000000786 <sem_up>:
.global sem_up
sem_up:
 li a7, SYS_sem_up
 786:	48e9                	li	a7,26
 ecall
 788:	00000073          	ecall
 ret
 78c:	8082                	ret

000000000000078e <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 78e:	1101                	addi	sp,sp,-32
 790:	ec06                	sd	ra,24(sp)
 792:	e822                	sd	s0,16(sp)
 794:	1000                	addi	s0,sp,32
 796:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 79a:	4605                	li	a2,1
 79c:	fef40593          	addi	a1,s0,-17
 7a0:	f47ff0ef          	jal	6e6 <write>
}
 7a4:	60e2                	ld	ra,24(sp)
 7a6:	6442                	ld	s0,16(sp)
 7a8:	6105                	addi	sp,sp,32
 7aa:	8082                	ret

00000000000007ac <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 7ac:	715d                	addi	sp,sp,-80
 7ae:	e486                	sd	ra,72(sp)
 7b0:	e0a2                	sd	s0,64(sp)
 7b2:	f84a                	sd	s2,48(sp)
 7b4:	f44e                	sd	s3,40(sp)
 7b6:	0880                	addi	s0,sp,80
 7b8:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
 7ba:	00d036b3          	snez	a3,a3
 7be:	03f5d793          	srli	a5,a1,0x3f
 7c2:	8efd                	and	a3,a3,a5
  neg = 0;
 7c4:	4301                	li	t1,0
  if (sgn && xx < 0) {
 7c6:	c681                	beqz	a3,7ce <printint+0x22>
    neg = 1;
    x = -xx;
 7c8:	40b005b3          	neg	a1,a1
    neg = 1;
 7cc:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 7ce:	fb840993          	addi	s3,s0,-72
  neg = 0;
 7d2:	86ce                	mv	a3,s3
  i = 0;
 7d4:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
 7d6:	00000817          	auipc	a6,0x0
 7da:	63280813          	addi	a6,a6,1586 # e08 <digits>
 7de:	88ba                	mv	a7,a4
 7e0:	0017051b          	addiw	a0,a4,1
 7e4:	872a                	mv	a4,a0
 7e6:	02c5f7b3          	remu	a5,a1,a2
 7ea:	97c2                	add	a5,a5,a6
 7ec:	0007c783          	lbu	a5,0(a5)
 7f0:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
 7f4:	87ae                	mv	a5,a1
 7f6:	02c5d5b3          	divu	a1,a1,a2
 7fa:	0685                	addi	a3,a3,1
 7fc:	fec7f1e3          	bgeu	a5,a2,7de <printint+0x32>
  if (neg)
 800:	00030b63          	beqz	t1,816 <printint+0x6a>
    buf[i++] = '-';
 804:	fd040793          	addi	a5,s0,-48
 808:	953e                	add	a0,a0,a5
 80a:	02d00793          	li	a5,45
 80e:	fef50423          	sb	a5,-24(a0)
 812:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
 816:	02e05563          	blez	a4,840 <printint+0x94>
 81a:	fc26                	sd	s1,56(sp)
 81c:	377d                	addiw	a4,a4,-1
 81e:	00e984b3          	add	s1,s3,a4
 822:	19fd                	addi	s3,s3,-1
 824:	99ba                	add	s3,s3,a4
 826:	1702                	slli	a4,a4,0x20
 828:	9301                	srli	a4,a4,0x20
 82a:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 82e:	0004c583          	lbu	a1,0(s1)
 832:	854a                	mv	a0,s2
 834:	f5bff0ef          	jal	78e <putc>
  while (--i >= 0)
 838:	14fd                	addi	s1,s1,-1
 83a:	ff349ae3          	bne	s1,s3,82e <printint+0x82>
 83e:	74e2                	ld	s1,56(sp)
}
 840:	60a6                	ld	ra,72(sp)
 842:	6406                	ld	s0,64(sp)
 844:	7942                	ld	s2,48(sp)
 846:	79a2                	ld	s3,40(sp)
 848:	6161                	addi	sp,sp,80
 84a:	8082                	ret

000000000000084c <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 84c:	711d                	addi	sp,sp,-96
 84e:	ec86                	sd	ra,88(sp)
 850:	e8a2                	sd	s0,80(sp)
 852:	e4a6                	sd	s1,72(sp)
 854:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
 856:	0005c483          	lbu	s1,0(a1)
 85a:	2a048063          	beqz	s1,afa <vprintf+0x2ae>
 85e:	e0ca                	sd	s2,64(sp)
 860:	fc4e                	sd	s3,56(sp)
 862:	f852                	sd	s4,48(sp)
 864:	f456                	sd	s5,40(sp)
 866:	f05a                	sd	s6,32(sp)
 868:	ec5e                	sd	s7,24(sp)
 86a:	e862                	sd	s8,16(sp)
 86c:	8b2a                	mv	s6,a0
 86e:	8a2e                	mv	s4,a1
 870:	8bb2                	mv	s7,a2
  state = 0;
 872:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
 874:	4901                	li	s2,0
 876:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
 878:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
 87c:	06400c13          	li	s8,100
 880:	a00d                	j	8a2 <vprintf+0x56>
        putc(fd, c0);
 882:	85a6                	mv	a1,s1
 884:	855a                	mv	a0,s6
 886:	f09ff0ef          	jal	78e <putc>
 88a:	a019                	j	890 <vprintf+0x44>
    } else if (state == '%') {
 88c:	03598363          	beq	s3,s5,8b2 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
 890:	0019079b          	addiw	a5,s2,1
 894:	893e                	mv	s2,a5
 896:	873e                	mv	a4,a5
 898:	97d2                	add	a5,a5,s4
 89a:	0007c483          	lbu	s1,0(a5)
 89e:	24048763          	beqz	s1,aec <vprintf+0x2a0>
    c0 = fmt[i] & 0xff;
 8a2:	0004879b          	sext.w	a5,s1
    if (state == 0) {
 8a6:	fe0993e3          	bnez	s3,88c <vprintf+0x40>
      if (c0 == '%') {
 8aa:	fd579ce3          	bne	a5,s5,882 <vprintf+0x36>
        state = '%';
 8ae:	89be                	mv	s3,a5
 8b0:	b7c5                	j	890 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
 8b2:	00ea06b3          	add	a3,s4,a4
 8b6:	0016c603          	lbu	a2,1(a3)
      if (c1)
 8ba:	24060563          	beqz	a2,b04 <vprintf+0x2b8>
      if (c0 == 'd') {
 8be:	0b878763          	beq	a5,s8,96c <vprintf+0x120>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
 8c2:	f9478693          	addi	a3,a5,-108
 8c6:	0016b693          	seqz	a3,a3
 8ca:	f9c60593          	addi	a1,a2,-100
 8ce:	0015b593          	seqz	a1,a1
 8d2:	8df5                	and	a1,a1,a3
 8d4:	e9c5                	bnez	a1,984 <vprintf+0x138>
        c2 = fmt[i + 2] & 0xff;
 8d6:	9752                	add	a4,a4,s4
 8d8:	00274503          	lbu	a0,2(a4)
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 8dc:	f9460713          	addi	a4,a2,-108
 8e0:	00173713          	seqz	a4,a4
 8e4:	8f75                	and	a4,a4,a3
 8e6:	f9c50593          	addi	a1,a0,-100
 8ea:	0015b593          	seqz	a1,a1
 8ee:	8df9                	and	a1,a1,a4
 8f0:	e5dd                	bnez	a1,99e <vprintf+0x152>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if (c0 == 'u') {
 8f2:	07500593          	li	a1,117
 8f6:	0cb78163          	beq	a5,a1,9b8 <vprintf+0x16c>
        printint(fd, va_arg(ap, uint32), 10, 0);
      } else if (c0 == 'l' && c1 == 'u') {
 8fa:	f8b60593          	addi	a1,a2,-117
 8fe:	0015b593          	seqz	a1,a1
 902:	8df5                	and	a1,a1,a3
 904:	e5f1                	bnez	a1,9d0 <vprintf+0x184>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
 906:	f8b50593          	addi	a1,a0,-117
 90a:	0015b593          	seqz	a1,a1
 90e:	8df9                	and	a1,a1,a4
 910:	ede9                	bnez	a1,9ea <vprintf+0x19e>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if (c0 == 'x') {
 912:	07800593          	li	a1,120
 916:	0eb78763          	beq	a5,a1,a04 <vprintf+0x1b8>
        printint(fd, va_arg(ap, uint32), 16, 0);
      } else if (c0 == 'l' && c1 == 'x') {
 91a:	f8860613          	addi	a2,a2,-120
 91e:	00163613          	seqz	a2,a2
 922:	8ef1                	and	a3,a3,a2
 924:	0e069c63          	bnez	a3,a1c <vprintf+0x1d0>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
 928:	f8850513          	addi	a0,a0,-120
 92c:	00153513          	seqz	a0,a0
 930:	8f69                	and	a4,a4,a0
 932:	10071263          	bnez	a4,a36 <vprintf+0x1ea>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if (c0 == 'p') {
 936:	07000713          	li	a4,112
 93a:	10e78a63          	beq	a5,a4,a4e <vprintf+0x202>
        printptr(fd, va_arg(ap, uint64));
      } else if (c0 == 'c') {
 93e:	06300713          	li	a4,99
 942:	14e78a63          	beq	a5,a4,a96 <vprintf+0x24a>
        putc(fd, va_arg(ap, uint32));
      } else if (c0 == 's') {
 946:	07300713          	li	a4,115
 94a:	16e78063          	beq	a5,a4,aaa <vprintf+0x25e>
        if ((s = va_arg(ap, char *)) == 0)
          s = "(null)";
        for (; *s; s++)
          putc(fd, *s);
      } else if (c0 == '%') {
 94e:	02500713          	li	a4,37
 952:	18e78863          	beq	a5,a4,ae2 <vprintf+0x296>
        putc(fd, '%');
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 956:	02500593          	li	a1,37
 95a:	855a                	mv	a0,s6
 95c:	e33ff0ef          	jal	78e <putc>
        putc(fd, c0);
 960:	85a6                	mv	a1,s1
 962:	855a                	mv	a0,s6
 964:	e2bff0ef          	jal	78e <putc>
      }

      state = 0;
 968:	4981                	li	s3,0
 96a:	b71d                	j	890 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 96c:	008b8493          	addi	s1,s7,8
 970:	4685                	li	a3,1
 972:	4629                	li	a2,10
 974:	000ba583          	lw	a1,0(s7)
 978:	855a                	mv	a0,s6
 97a:	e33ff0ef          	jal	7ac <printint>
 97e:	8ba6                	mv	s7,s1
      state = 0;
 980:	4981                	li	s3,0
 982:	b739                	j	890 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 1);
 984:	008b8493          	addi	s1,s7,8
 988:	4685                	li	a3,1
 98a:	4629                	li	a2,10
 98c:	000bb583          	ld	a1,0(s7)
 990:	855a                	mv	a0,s6
 992:	e1bff0ef          	jal	7ac <printint>
        i += 1;
 996:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 998:	8ba6                	mv	s7,s1
      state = 0;
 99a:	4981                	li	s3,0
 99c:	bdd5                	j	890 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 1);
 99e:	008b8493          	addi	s1,s7,8
 9a2:	4685                	li	a3,1
 9a4:	4629                	li	a2,10
 9a6:	000bb583          	ld	a1,0(s7)
 9aa:	855a                	mv	a0,s6
 9ac:	e01ff0ef          	jal	7ac <printint>
        i += 2;
 9b0:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 9b2:	8ba6                	mv	s7,s1
      state = 0;
 9b4:	4981                	li	s3,0
        i += 2;
 9b6:	bde9                	j	890 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 9b8:	008b8493          	addi	s1,s7,8
 9bc:	4681                	li	a3,0
 9be:	4629                	li	a2,10
 9c0:	000be583          	lwu	a1,0(s7)
 9c4:	855a                	mv	a0,s6
 9c6:	de7ff0ef          	jal	7ac <printint>
 9ca:	8ba6                	mv	s7,s1
      state = 0;
 9cc:	4981                	li	s3,0
 9ce:	b5c9                	j	890 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 9d0:	008b8493          	addi	s1,s7,8
 9d4:	4681                	li	a3,0
 9d6:	4629                	li	a2,10
 9d8:	000bb583          	ld	a1,0(s7)
 9dc:	855a                	mv	a0,s6
 9de:	dcfff0ef          	jal	7ac <printint>
        i += 1;
 9e2:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 9e4:	8ba6                	mv	s7,s1
      state = 0;
 9e6:	4981                	li	s3,0
 9e8:	b565                	j	890 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 9ea:	008b8493          	addi	s1,s7,8
 9ee:	4681                	li	a3,0
 9f0:	4629                	li	a2,10
 9f2:	000bb583          	ld	a1,0(s7)
 9f6:	855a                	mv	a0,s6
 9f8:	db5ff0ef          	jal	7ac <printint>
        i += 2;
 9fc:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 9fe:	8ba6                	mv	s7,s1
      state = 0;
 a00:	4981                	li	s3,0
        i += 2;
 a02:	b579                	j	890 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 a04:	008b8493          	addi	s1,s7,8
 a08:	4681                	li	a3,0
 a0a:	4641                	li	a2,16
 a0c:	000be583          	lwu	a1,0(s7)
 a10:	855a                	mv	a0,s6
 a12:	d9bff0ef          	jal	7ac <printint>
 a16:	8ba6                	mv	s7,s1
      state = 0;
 a18:	4981                	li	s3,0
 a1a:	bd9d                	j	890 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 a1c:	008b8493          	addi	s1,s7,8
 a20:	4681                	li	a3,0
 a22:	4641                	li	a2,16
 a24:	000bb583          	ld	a1,0(s7)
 a28:	855a                	mv	a0,s6
 a2a:	d83ff0ef          	jal	7ac <printint>
        i += 1;
 a2e:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 a30:	8ba6                	mv	s7,s1
      state = 0;
 a32:	4981                	li	s3,0
 a34:	bdb1                	j	890 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 a36:	008b8493          	addi	s1,s7,8
 a3a:	4641                	li	a2,16
 a3c:	000bb583          	ld	a1,0(s7)
 a40:	855a                	mv	a0,s6
 a42:	d6bff0ef          	jal	7ac <printint>
        i += 2;
 a46:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 a48:	8ba6                	mv	s7,s1
      state = 0;
 a4a:	4981                	li	s3,0
        i += 2;
 a4c:	b591                	j	890 <vprintf+0x44>
 a4e:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 a50:	008b8793          	addi	a5,s7,8
 a54:	8cbe                	mv	s9,a5
 a56:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 a5a:	03000593          	li	a1,48
 a5e:	855a                	mv	a0,s6
 a60:	d2fff0ef          	jal	78e <putc>
  putc(fd, 'x');
 a64:	07800593          	li	a1,120
 a68:	855a                	mv	a0,s6
 a6a:	d25ff0ef          	jal	78e <putc>
 a6e:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 a70:	00000b97          	auipc	s7,0x0
 a74:	398b8b93          	addi	s7,s7,920 # e08 <digits>
 a78:	03c9d793          	srli	a5,s3,0x3c
 a7c:	97de                	add	a5,a5,s7
 a7e:	0007c583          	lbu	a1,0(a5)
 a82:	855a                	mv	a0,s6
 a84:	d0bff0ef          	jal	78e <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 a88:	0992                	slli	s3,s3,0x4
 a8a:	34fd                	addiw	s1,s1,-1
 a8c:	f4f5                	bnez	s1,a78 <vprintf+0x22c>
        printptr(fd, va_arg(ap, uint64));
 a8e:	8be6                	mv	s7,s9
      state = 0;
 a90:	4981                	li	s3,0
 a92:	6ca2                	ld	s9,8(sp)
 a94:	bbf5                	j	890 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 a96:	008b8493          	addi	s1,s7,8
 a9a:	000bc583          	lbu	a1,0(s7)
 a9e:	855a                	mv	a0,s6
 aa0:	cefff0ef          	jal	78e <putc>
 aa4:	8ba6                	mv	s7,s1
      state = 0;
 aa6:	4981                	li	s3,0
 aa8:	b3e5                	j	890 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 aaa:	008b8993          	addi	s3,s7,8
 aae:	000bb483          	ld	s1,0(s7)
 ab2:	cc91                	beqz	s1,ace <vprintf+0x282>
        for (; *s; s++)
 ab4:	0004c583          	lbu	a1,0(s1)
 ab8:	c195                	beqz	a1,adc <vprintf+0x290>
          putc(fd, *s);
 aba:	855a                	mv	a0,s6
 abc:	cd3ff0ef          	jal	78e <putc>
        for (; *s; s++)
 ac0:	0485                	addi	s1,s1,1
 ac2:	0004c583          	lbu	a1,0(s1)
 ac6:	f9f5                	bnez	a1,aba <vprintf+0x26e>
        if ((s = va_arg(ap, char *)) == 0)
 ac8:	8bce                	mv	s7,s3
      state = 0;
 aca:	4981                	li	s3,0
 acc:	b3d1                	j	890 <vprintf+0x44>
          s = "(null)";
 ace:	00000497          	auipc	s1,0x0
 ad2:	33248493          	addi	s1,s1,818 # e00 <malloc+0x200>
        for (; *s; s++)
 ad6:	02800593          	li	a1,40
 ada:	b7c5                	j	aba <vprintf+0x26e>
        if ((s = va_arg(ap, char *)) == 0)
 adc:	8bce                	mv	s7,s3
      state = 0;
 ade:	4981                	li	s3,0
 ae0:	bb45                	j	890 <vprintf+0x44>
        putc(fd, '%');
 ae2:	85be                	mv	a1,a5
 ae4:	855a                	mv	a0,s6
 ae6:	ca9ff0ef          	jal	78e <putc>
 aea:	bdbd                	j	968 <vprintf+0x11c>
 aec:	6906                	ld	s2,64(sp)
 aee:	79e2                	ld	s3,56(sp)
 af0:	7a42                	ld	s4,48(sp)
 af2:	7aa2                	ld	s5,40(sp)
 af4:	7b02                	ld	s6,32(sp)
 af6:	6be2                	ld	s7,24(sp)
 af8:	6c42                	ld	s8,16(sp)
    }
  }
}
 afa:	60e6                	ld	ra,88(sp)
 afc:	6446                	ld	s0,80(sp)
 afe:	64a6                	ld	s1,72(sp)
 b00:	6125                	addi	sp,sp,96
 b02:	8082                	ret
      if (c0 == 'd') {
 b04:	06400713          	li	a4,100
 b08:	e6e782e3          	beq	a5,a4,96c <vprintf+0x120>
      } else if (c0 == 'l' && c1 == 'd') {
 b0c:	f9478693          	addi	a3,a5,-108
 b10:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 b14:	8532                	mv	a0,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 b16:	4701                	li	a4,0
 b18:	bbe9                	j	8f2 <vprintf+0xa6>

0000000000000b1a <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 b1a:	715d                	addi	sp,sp,-80
 b1c:	ec06                	sd	ra,24(sp)
 b1e:	e822                	sd	s0,16(sp)
 b20:	1000                	addi	s0,sp,32
 b22:	e010                	sd	a2,0(s0)
 b24:	e414                	sd	a3,8(s0)
 b26:	e818                	sd	a4,16(s0)
 b28:	ec1c                	sd	a5,24(s0)
 b2a:	03043023          	sd	a6,32(s0)
 b2e:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 b32:	8622                	mv	a2,s0
 b34:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 b38:	d15ff0ef          	jal	84c <vprintf>
}
 b3c:	60e2                	ld	ra,24(sp)
 b3e:	6442                	ld	s0,16(sp)
 b40:	6161                	addi	sp,sp,80
 b42:	8082                	ret

0000000000000b44 <printf>:

void
printf(const char *fmt, ...)
{
 b44:	711d                	addi	sp,sp,-96
 b46:	ec06                	sd	ra,24(sp)
 b48:	e822                	sd	s0,16(sp)
 b4a:	1000                	addi	s0,sp,32
 b4c:	e40c                	sd	a1,8(s0)
 b4e:	e810                	sd	a2,16(s0)
 b50:	ec14                	sd	a3,24(s0)
 b52:	f018                	sd	a4,32(s0)
 b54:	f41c                	sd	a5,40(s0)
 b56:	03043823          	sd	a6,48(s0)
 b5a:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 b5e:	00840613          	addi	a2,s0,8
 b62:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 b66:	85aa                	mv	a1,a0
 b68:	4505                	li	a0,1
 b6a:	ce3ff0ef          	jal	84c <vprintf>
}
 b6e:	60e2                	ld	ra,24(sp)
 b70:	6442                	ld	s0,16(sp)
 b72:	6125                	addi	sp,sp,96
 b74:	8082                	ret

0000000000000b76 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 b76:	1141                	addi	sp,sp,-16
 b78:	e406                	sd	ra,8(sp)
 b7a:	e022                	sd	s0,0(sp)
 b7c:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
 b7e:	ff050713          	addi	a4,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 b82:	00001797          	auipc	a5,0x1
 b86:	49e7b783          	ld	a5,1182(a5) # 2020 <freep>
 b8a:	a095                	j	bee <free+0x78>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if (bp + bp->s.size == p->s.ptr) {
 b8c:	ff852583          	lw	a1,-8(a0)
 b90:	6390                	ld	a2,0(a5)
 b92:	02059813          	slli	a6,a1,0x20
 b96:	01c85693          	srli	a3,a6,0x1c
 b9a:	96ba                	add	a3,a3,a4
 b9c:	02d60563          	beq	a2,a3,bc6 <free+0x50>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 ba0:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
 ba4:	4790                	lw	a2,8(a5)
 ba6:	02061593          	slli	a1,a2,0x20
 baa:	01c5d693          	srli	a3,a1,0x1c
 bae:	96be                	add	a3,a3,a5
 bb0:	02d70263          	beq	a4,a3,bd4 <free+0x5e>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 bb4:	e398                	sd	a4,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 bb6:	00001717          	auipc	a4,0x1
 bba:	46f73523          	sd	a5,1130(a4) # 2020 <freep>
}
 bbe:	60a2                	ld	ra,8(sp)
 bc0:	6402                	ld	s0,0(sp)
 bc2:	0141                	addi	sp,sp,16
 bc4:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 bc6:	4614                	lw	a3,8(a2)
 bc8:	9ead                	addw	a3,a3,a1
 bca:	fed52c23          	sw	a3,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 bce:	6394                	ld	a3,0(a5)
 bd0:	6290                	ld	a2,0(a3)
 bd2:	b7f9                	j	ba0 <free+0x2a>
    p->s.size += bp->s.size;
 bd4:	ff852703          	lw	a4,-8(a0)
 bd8:	9f31                	addw	a4,a4,a2
 bda:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 bdc:	ff053703          	ld	a4,-16(a0)
 be0:	bfd1                	j	bb4 <free+0x3e>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 be2:	6394                	ld	a3,0(a5)
 be4:	00d7e463          	bltu	a5,a3,bec <free+0x76>
 be8:	fad762e3          	bltu	a4,a3,b8c <free+0x16>
 bec:	87b6                	mv	a5,a3
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 bee:	fee7fae3          	bgeu	a5,a4,be2 <free+0x6c>
 bf2:	6394                	ld	a3,0(a5)
 bf4:	f8d76ce3          	bltu	a4,a3,b8c <free+0x16>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 bf8:	f8d7fae3          	bgeu	a5,a3,b8c <free+0x16>
 bfc:	87b6                	mv	a5,a3
 bfe:	bfc5                	j	bee <free+0x78>

0000000000000c00 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
 c00:	7139                	addi	sp,sp,-64
 c02:	fc06                	sd	ra,56(sp)
 c04:	f822                	sd	s0,48(sp)
 c06:	f04a                	sd	s2,32(sp)
 c08:	ec4e                	sd	s3,24(sp)
 c0a:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
 c0c:	02051993          	slli	s3,a0,0x20
 c10:	0209d993          	srli	s3,s3,0x20
 c14:	09bd                	addi	s3,s3,15
 c16:	0049d993          	srli	s3,s3,0x4
 c1a:	2985                	addiw	s3,s3,1
 c1c:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
 c1e:	00001517          	auipc	a0,0x1
 c22:	40253503          	ld	a0,1026(a0) # 2020 <freep>
 c26:	c905                	beqz	a0,c56 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 c28:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 c2a:	4798                	lw	a4,8(a5)
 c2c:	09377663          	bgeu	a4,s3,cb8 <malloc+0xb8>
 c30:	f426                	sd	s1,40(sp)
 c32:	e852                	sd	s4,16(sp)
 c34:	e456                	sd	s5,8(sp)
 c36:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
 c38:	8a4e                	mv	s4,s3
 c3a:	6705                	lui	a4,0x1
 c3c:	00e9f363          	bgeu	s3,a4,c42 <malloc+0x42>
 c40:	6a05                	lui	s4,0x1
 c42:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 c46:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
 c4a:	00001497          	auipc	s1,0x1
 c4e:	3d648493          	addi	s1,s1,982 # 2020 <freep>
  if (p == SBRK_ERROR)
 c52:	5afd                	li	s5,-1
 c54:	a83d                	j	c92 <malloc+0x92>
 c56:	f426                	sd	s1,40(sp)
 c58:	e852                	sd	s4,16(sp)
 c5a:	e456                	sd	s5,8(sp)
 c5c:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 c5e:	00009797          	auipc	a5,0x9
 c62:	5d278793          	addi	a5,a5,1490 # a230 <base>
 c66:	00001717          	auipc	a4,0x1
 c6a:	3af73d23          	sd	a5,954(a4) # 2020 <freep>
 c6e:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 c70:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
 c74:	b7d1                	j	c38 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 c76:	6398                	ld	a4,0(a5)
 c78:	e118                	sd	a4,0(a0)
 c7a:	a899                	j	cd0 <malloc+0xd0>
  hp->s.size = nu;
 c7c:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
 c80:	0541                	addi	a0,a0,16
 c82:	ef5ff0ef          	jal	b76 <free>
  return freep;
 c86:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
 c88:	c125                	beqz	a0,ce8 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 c8a:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 c8c:	4798                	lw	a4,8(a5)
 c8e:	03277163          	bgeu	a4,s2,cb0 <malloc+0xb0>
    if (p == freep)
 c92:	6098                	ld	a4,0(s1)
 c94:	853e                	mv	a0,a5
 c96:	fef71ae3          	bne	a4,a5,c8a <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 c9a:	8552                	mv	a0,s4
 c9c:	9f7ff0ef          	jal	692 <sbrk>
  if (p == SBRK_ERROR)
 ca0:	fd551ee3          	bne	a0,s5,c7c <malloc+0x7c>
        return 0;
 ca4:	4501                	li	a0,0
 ca6:	74a2                	ld	s1,40(sp)
 ca8:	6a42                	ld	s4,16(sp)
 caa:	6aa2                	ld	s5,8(sp)
 cac:	6b02                	ld	s6,0(sp)
 cae:	a03d                	j	cdc <malloc+0xdc>
 cb0:	74a2                	ld	s1,40(sp)
 cb2:	6a42                	ld	s4,16(sp)
 cb4:	6aa2                	ld	s5,8(sp)
 cb6:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
 cb8:	fae90fe3          	beq	s2,a4,c76 <malloc+0x76>
        p->s.size -= nunits;
 cbc:	4137073b          	subw	a4,a4,s3
 cc0:	c798                	sw	a4,8(a5)
        p += p->s.size;
 cc2:	02071693          	slli	a3,a4,0x20
 cc6:	01c6d713          	srli	a4,a3,0x1c
 cca:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 ccc:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 cd0:	00001717          	auipc	a4,0x1
 cd4:	34a73823          	sd	a0,848(a4) # 2020 <freep>
      return (void *)(p + 1);
 cd8:	01078513          	addi	a0,a5,16
  }
}
 cdc:	70e2                	ld	ra,56(sp)
 cde:	7442                	ld	s0,48(sp)
 ce0:	7902                	ld	s2,32(sp)
 ce2:	69e2                	ld	s3,24(sp)
 ce4:	6121                	addi	sp,sp,64
 ce6:	8082                	ret
 ce8:	74a2                	ld	s1,40(sp)
 cea:	6a42                	ld	s4,16(sp)
 cec:	6aa2                	ld	s5,8(sp)
 cee:	6b02                	ld	s6,0(sp)
 cf0:	b7f5                	j	cdc <malloc+0xdc>
