PROGRAM PLC_PRG
VAR
    bStart         : BOOL;
    bStop          : BOOL := TRUE;
    rTemp          : REAL := 25.0;
    a              : BOOL; // Самоподхват запуска
    b              : BOOL; // Защёлка аварии перегрева
    c              : BOOL; // Флаг: температура > 85.0
    d              : BOOL; // Флаг: температура >= 70.0
    fbOffDelay     : TOF;  // Таймер продувки 10 сек
END_VAR
VAR_OUTPUT
    bFan           : BOOL;
    bOverheatAlarm : BOOL;
END_VAR

// Цепь 0001: Самоподхват пуска
a := (bStart OR a) AND (NOT b) AND bStop;

// Цепь 0002: Таймер продувки и выход на вентилятор
fbOffDelay(IN := a, PT := T#10s);
bFan := fbOffDelay.Q AND (NOT b);

// Цепь 0003 и 0004: Сравнения температуры
c := rTemp > 85.0;
d := rTemp >= 70.0;

// Цепь 0005: Защёлка аварии со сбросом по bStart при температуре < 70.0
b := (c OR b) AND (d OR NOT bStart);
bOverheatAlarm := b;
