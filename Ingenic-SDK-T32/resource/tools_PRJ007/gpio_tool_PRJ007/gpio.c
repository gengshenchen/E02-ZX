#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <fcntl.h>
#include <sys/mman.h>
#include <string.h>
#include <ctype.h>
#include "gpio.h"

struct gpio_parameter
{
    int gpio_pin;
    int group;
    int drive_strength;
    int gpio_pull;
    int function;
};

char *drive_com_tab[4] = {"2ma", "4ma", "8ma", "12ma"};
char *pull_com_tab[3] = {"up", "down", "no"};
char *func_com_tab[7] = {"func0", "func1", "func2", "func3", "out0", "out1", "input"};

// struct parameter_table
// {
//     uint8 Traverse;
//     char **tab;
// };

// struct parameter_table drive_tab = {1, drive_com_tab};
// struct parameter_table pull_tab = {1, pull_com_tab};
// struct parameter_table func_tab = {1, func_com_tab};

void travers_table(struct gpio_parameter *gpio_par, char *str)
{
    int i;
    for (i = 0; i < 4; ++i)
    {
        if (strcasecmp(drive_com_tab[i], str) == 0)
        {
            gpio_par->drive_strength = i;
            return;
        }
    }
    for (i = 0; i < 3; ++i)
    {
        if (strcasecmp(pull_com_tab[i], str) == 0)
        {
            gpio_par->gpio_pull = i;
            return;
        }
    }
    for (i = 0; i < 7; ++i)
    {
        if (strcasecmp(func_com_tab[i], str) == 0)
        {
            gpio_par->function = i;
            return;
        }
    }
}

int my_atoi(char *nptr)
{
    char *cp = NULL;
    int value = 0;
    for (cp = nptr; isdigit(*cp); ++cp)
    {
        value = value * 10 + (*cp - '0');
    }
    // printf("val=%d\n",value);
    // printf("*cp=%c,*cp=%d\n",*cp,*cp);
    if (*cp)
        return -1;
    else
        return value;
}

void gpio_set_pull(struct gpio_parameter gpio_par)
{
    if (gpio_par.gpio_pull == 0)
    { /*pull up*/
        PxPDENC(gpio_base) = 1 << gpio_par.gpio_pin;
        PxPUENS(gpio_base) = 1 << gpio_par.gpio_pin;
    }
    else if (gpio_par.gpio_pull == 1)
    { /*pull down*/
        PxPUENC(gpio_base) = 1 << gpio_par.gpio_pin;
        PxPDENS(gpio_base) = 1 << gpio_par.gpio_pin;
    }
    else if (gpio_par.gpio_pull == 2)
    { /*UP and DOWN Disable*/
        PxPDENC(gpio_base) = 1 << gpio_par.gpio_pin;
        PxPUENC(gpio_base) = 1 << gpio_par.gpio_pin;
    }
}
void gpio_set_func(struct gpio_parameter gpio_par)
{
    uint32 pin_mask = 1 << gpio_par.gpio_pin;

    PZINTC(gpio_base) = pin_mask;
    if (gpio_par.function > 3)
    {
        PZMSKS(gpio_base) = pin_mask;
        switch (gpio_par.function)
        {
        case 4:
            PZPAT1C(gpio_base) = pin_mask;
            PZPAT0C(gpio_base) = pin_mask;
            break;
        case 5:
            PZPAT1C(gpio_base) = pin_mask;
            PZPAT0S(gpio_base) = pin_mask;
            break;
        case 6:
            PZPAT1S(gpio_base) = pin_mask;
            break;
        default:
            printf("Function parameter error!!!\n");
            break;
        }
    }
    else
    {
        PZMSKC(gpio_base) = pin_mask;
        switch (gpio_par.function)
        {
        case 0:
            PZPAT1C(gpio_base) = pin_mask;
            PZPAT0C(gpio_base) = pin_mask;
            break;
        case 1:
            PZPAT1C(gpio_base) = pin_mask;
            PZPAT0S(gpio_base) = pin_mask;
            break;
        case 2:
            PZPAT1S(gpio_base) = pin_mask;
            PZPAT0C(gpio_base) = pin_mask;
            break;
        case 3:
            PZPAT1S(gpio_base) = pin_mask;
            PZPAT0S(gpio_base) = pin_mask;
            break;
        default:
            printf("Function parameter error!!!\n");
            break;
        }
    }
    PZGID2LD(gpio_base) = gpio_par.group;
}
void gpio_set_drive_strength(struct gpio_parameter gpio_par)
{
    uint32 pin_offset = (gpio_par.gpio_pin % 16) * 2;
    uint32 ma;
    if (gpio_par.drive_strength >= 0 && gpio_par.drive_strength < 4)
    {
        ma = gpio_par.drive_strength;
    }
    else
    {
        printf("Drive strength parameter error!!!\n");
        return;
    }
    if (gpio_par.gpio_pin > 15)
    {
        if (ma & 0x01)
            PxDRVHS(gpio_base) = 1 << pin_offset;
        else
            PxDRVHC(gpio_base) = 1 << pin_offset;

        if (ma & 0x02)
            PxDRVHS(gpio_base) = 1 << (pin_offset + 1);
        else
            PxDRVHC(gpio_base) = 1 << (pin_offset + 1);
    }
    else
    {
        if (ma & 0x01)
            PxDRVLS(gpio_base) = 1 << pin_offset;
        else
            PxDRVLC(gpio_base) = 1 << pin_offset;

        if (ma & 0x02)
            PxDRVLS(gpio_base) = 1 << (pin_offset + 1);
        else
            PxDRVLC(gpio_base) = 1 << (pin_offset + 1);
    }
}

void gpio_show_pull(struct gpio_parameter gpio_par)
{
    uint32 pin_mask = 1 << gpio_par.gpio_pin;
    if (PxPUEN(gpio_base) & pin_mask)
    {
        printf("Pull up enable\n");
    }
    else
    {
        printf("Pull up disable\n");
    }
    if (PxPDEN(gpio_base) & pin_mask)
    {
        printf("Pull down enable\n");
    }
    else
    {
        printf("Pull down disable\n");
    }
}
void gpio_show_func(struct gpio_parameter gpio_par)
{
    uint32 pin_mask = 1 << gpio_par.gpio_pin;
    uint32 pxint = PxINT(gpio_base);
    uint32 pxmsk = PxMSK(gpio_base);
    uint32 pxpat1 = PxPAT1(gpio_base);
    uint32 pxpat0 = PxPAT0(gpio_base);
    printf("PxINT= 0x%08x\n", pxint);
    printf("PxMSK= 0x%08x\n", pxmsk);
    printf("PxPAT1=0x%08x\n", pxpat1);
    printf("PxPAT0=0x%08x\n", pxpat0);
    printf("INT  MSK  PAT1  PAT0\n");
    printf(" %d    %d    %d     %d\n", !!(pxint & pin_mask), !!(pxmsk & pin_mask), !!(pxpat1 & pin_mask), !!(pxpat0 & pin_mask));
    printf("GPIO pin level:%d\n", !!(PxPIN(gpio_base) & pin_mask));
    if (pxint & pin_mask)
    {
        if (pxpat1 & pin_mask)
        {
            if (pxpat0 & pin_mask)
            {
                printf("Rise Edge trigger interrupt\n"); //上升沿中断
            }
            else
            {
                printf("Fall Edge trigger interrupt\n"); //下降沿中断
            }
        }
        else
        {
            if (pxpat0 & pin_mask)
            {
                printf("High Level trigger interrupt\n"); //高电平中断
            }
            else
            {
                printf("Low  Level trigger interrupt\n"); //低电平中断
            }
        }
        if (pxmsk & pin_mask)
        {
            printf("interrupt is disable\n");
        }
        else
        {
            printf("interrupt is enable\n");
        }
    }
    else
    {
        if (pxmsk & pin_mask)
        {
            if (pxpat1 & pin_mask)
            {
                printf("gpio status is input=%d\n", !!(PxPIN(gpio_base) & pin_mask));
            }
            else
            {
                printf("gpio status is output=%d\n", !!(pxpat0 & pin_mask));
            }
        }
        else
        {
            if (pxpat1 & pin_mask)
            {
                printf("gpio status is func %d\n", (!!(pxpat0 & pin_mask)) + 2);
            }
            else
            {
                printf("gpio status is func %d\n", !!(pxpat0 & pin_mask));
            }
        }
    }
}

void gpio_show_drive_strength(struct gpio_parameter gpio_par)
{
    uint32 pin_offset = (gpio_par.gpio_pin % 16) * 2;
    if (gpio_par.gpio_pin > 15)
    {
        switch ((PxDRVH(gpio_base) >> pin_offset) & 0x3)
        {
        case 0:
            printf("Drive strength is 2mA\n");
            break;
        case 1:
            printf("Drive strength is 4mA\n");
            break;
        case 2:
            printf("Drive strength is 8mA\n");
            break;
        case 3:
            printf("Drive strength is 12mA\n");
            break;
        }
    }
    else
    {
        switch ((PxDRVL(gpio_base) >> pin_offset) & 0x3)
        {
        case 0:
            printf("Drive strength is 2mA\n");
            break;
        case 1:
            printf("Drive strength is 4mA\n");
            break;
        case 2:
            printf("Drive strength is 8mA\n");
            break;
        case 3:
            printf("Drive strength is 12mA\n");
            break;
        }
    }
}

int main(int argc, char *argv[])
{
    int i;
    uint32 n = argc;
    struct gpio_parameter gpio_par;
    static int memfd = 0;
	//printf("argc=%d\n", argc);
       //printf("%s\n", argv[0]);

    if (n >= 3 && n < 7)
    {
        if (strcasecmp("A", argv[1]) == 0)
            gpio_par.group = 0;
        else if (strcasecmp("B", argv[1]) == 0)
            gpio_par.group = 1;
        else if (strcasecmp("C", argv[1]) == 0)
            gpio_par.group = 2;
        else
            goto error;

        gpio_par.gpio_pin = my_atoi(argv[2]);
        //printf("gpiopin=%d\n", gpio_par.gpio_pin);
        if (!(gpio_par.gpio_pin >= 0 && gpio_par.gpio_pin < 32))
            goto error;
    }
    else
        goto error;

    gpio_par.drive_strength = -1;
    gpio_par.function = -1;
    gpio_par.gpio_pull = -1;

    if (n > 3)
    {
        travers_table(&gpio_par, argv[3]);
    }
    if (n > 4)
    {
        travers_table(&gpio_par, argv[4]);
    }
    if (n > 5)
    {
        travers_table(&gpio_par, argv[5]);
    }
    //**********************************************************************

    if ((memfd = open("/dev/mem", O_RDWR | O_SYNC)) < 0)
    {
        printf("open /dev/mem failed!\n");
        return -1;
    }
    gpio_base = (uint32)mmap(NULL, 0x1000, PROT_READ | PROT_WRITE, MAP_SHARED, memfd, GPIOA_BASE_PHY + gpio_par.group * 0x1000);
    if (gpio_base == (uint32)MAP_FAILED)
    {
        printf("mmap failed!\n");
        goto mmapabc;
    }
    gpioz_base = (uint32)mmap(NULL, 0x1000, PROT_READ | PROT_WRITE, MAP_SHARED, memfd, GPIOZ_BASE_PHY);
    if (gpioz_base == (uint32)MAP_FAILED)
    {
        printf("mmap Z failed!\n");
        goto mmapz;
    }

    if (gpio_par.gpio_pull >= 0)
        gpio_set_pull(gpio_par);

    if (gpio_par.function >= 0)
    {
        gpio_set_func(gpio_par);
    }
    if (gpio_par.drive_strength >= 0)
        gpio_set_drive_strength(gpio_par);

    printf("-------- PRJ007 gpio status --------\n");
    gpio_show_func(gpio_par);
    gpio_show_pull(gpio_par);
    gpio_show_drive_strength(gpio_par);

    if (munmap((void *)gpioz_base, 0x1000) < 0) //Z
        printf("munmap Z failed!\n");
mmapz:
    if (munmap((void *)gpio_base, 0x1000) < 0) //ABC
        printf("munmap failed!\n");
mmapabc:
    close(memfd);

    printf("--------------------------------\n");
    return 0;

error:
    printf("Parameter error!!!\n");
    printf("./gpiotool <A|B|C> <0-31> [2ma|4ma|8ma|12ma] [up|down|no] [func0-3|out0|out1|input]\n");

    return 1;
}
