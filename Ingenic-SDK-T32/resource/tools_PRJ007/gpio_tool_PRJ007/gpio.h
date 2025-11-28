#ifndef __GPIO__H__
#define __GPIO__H__

typedef unsigned char  uint8;
typedef unsigned short uint16;
typedef unsigned int   uint32;
typedef unsigned long long uint64;

typedef signed char  int8;
typedef signed short int16;
typedef signed int   int32;
typedef signed long long int64;


#define GPIOA_BASE_PHY  0x10010000
#define GPIOB_BASE_PHY  0x10011000
#define GPIOC_BASE_PHY  0x10012000
#define GPIOZ_BASE_PHY  0x10017000

uint32 gpio_base=0;
uint32 gpioz_base=0;

#define  PxPIN(base)      (*(volatile uint32*)(base+0x000))

#define  PxINT(base)      (*(volatile uint32*)(base+0x010))
#define  PxINTS(base)     (*(volatile uint32*)(base+0x014))
#define  PxINTC(base)     (*(volatile uint32*)(base+0x018))

#define  PxMSK(base)      (*(volatile uint32*)(base+0x020))
#define  PxMSKS(base)     (*(volatile uint32*)(base+0x024))
#define  PxMSKC(base)     (*(volatile uint32*)(base+0x028))

#define  PxPAT1(base)     (*(volatile uint32*)(base+0x030))
#define  PxPAT1S(base)    (*(volatile uint32*)(base+0x034))
#define  PxPAT1C(base)    (*(volatile uint32*)(base+0x038))

#define  PxPAT0(base)     (*(volatile uint32*)(base+0x040))
#define  PxPAT0S(base)    (*(volatile uint32*)(base+0x044))
#define  PxPAT0C(base)    (*(volatile uint32*)(base+0x048))

#define  PxFLG(base)      (*(volatile uint32*)(base+0x050))
#define  PxFLGC(base)     (*(volatile uint32*)(base+0x058))
#define  PxGFCFG0(base)   (*(volatile uint32*)(base+0x070))
#define  PxGFCFG0S(base)  (*(volatile uint32*)(base+0x074))
#define  PxGFCFG0C(base)  (*(volatile uint32*)(base+0x078))
#define  PxGFCFG1(base)   (*(volatile uint32*)(base+0x080))
#define  PxGFCFG1S(base)  (*(volatile uint32*)(base+0x084))
#define  PxGFCFG1C(base)  (*(volatile uint32*)(base+0x088))
#define  PxGFCFG2(base)   (*(volatile uint32*)(base+0x090))
#define  PxGFCFG2S(base)  (*(volatile uint32*)(base+0x094))
#define  PxGFCFG2C(base)  (*(volatile uint32*)(base+0x098))
#define  PxGFCFG3(base)   (*(volatile uint32*)(base+0x0A0))
#define  PxGFCFG3S(base)  (*(volatile uint32*)(base+0x0A4))
#define  PxGFCFG3C(base)  (*(volatile uint32*)(base+0x0A8))

#define  PxPUEN(base)     (*(volatile uint32*)(base+0x110))
#define  PxPUENS(base)    (*(volatile uint32*)(base+0x114))
#define  PxPUENC(base)    (*(volatile uint32*)(base+0x118))
#define  PxPDEN(base)     (*(volatile uint32*)(base+0x120))
#define  PxPDENS(base)    (*(volatile uint32*)(base+0x124))
#define  PxPDENC(base)    (*(volatile uint32*)(base+0x128))

#define  PxDRVL(base)     (*(volatile uint32*)(base+0x130))
#define  PxDRVLS(base)    (*(volatile uint32*)(base+0x134))
#define  PxDRVLC(base)    (*(volatile uint32*)(base+0x138))
#define  PxDRVH(base)     (*(volatile uint32*)(base+0x140))
#define  PxDRVHS(base)    (*(volatile uint32*)(base+0x144))
#define  PxDRVHC(base)    (*(volatile uint32*)(base+0x148))

#define  PxSLW(base)      (*(volatile uint32*)(base+0x150))
#define  PxSLWS(base)     (*(volatile uint32*)(base+0x154))
#define  PxSLWC(base)     (*(volatile uint32*)(base+0x158))
#define  PxSMT(base)      (*(volatile uint32*)(base+0x160))
#define  PxSMTS(base)     (*(volatile uint32*)(base+0x164))
#define  PxSMTC(base)     (*(volatile uint32*)(base+0x168))
#define  PxIE(base)       (*(volatile uint32*)(base+0x180))

#define PZINTS(base)    (*(volatile uint32*)(base+0x14))
#define PZINTC(base)    (*(volatile uint32*)(base+0x18))
#define PZMSKS(base)    (*(volatile uint32*)(base+0x24))
#define PZMSKC(base)    (*(volatile uint32*)(base+0x28))
#define PZPAT1S(base)   (*(volatile uint32*)(base+0x34))
#define PZPAT1C(base)   (*(volatile uint32*)(base+0x38))
#define PZPAT0S(base)   (*(volatile uint32*)(base+0x44))
#define PZPAT0C(base)   (*(volatile uint32*)(base+0x48))
#define PZGID2LD(base)  (*(volatile uint32*)(base+0xF0))


#define GPDCR  (*(volatile uint32*)(0x0100))
#define GPDCRS (*(volatile uint32*)(0x0104))
#define GPDCRC (*(volatile uint32*)(0x0108))

#endif

