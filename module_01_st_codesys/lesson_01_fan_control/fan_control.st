PROGRAM PLC_PRG
VAR
    bStart         : BOOL;
    bStop          : BOOL := TRUE;
    rTemp          : REAL := 25.0;
    a              : BOOL; // Самоподхват запуска
    fbOffDelay     : TOF;  // Таймер продувки 10 сек
END_VAR
VAR_OUTPUT
    bFan           : BOOL;
    bOverheatAlarm : BOOL;
END_VAR

(* 1. Самоблокировка пуска с учетом стопа и аварии *)
a := (bStart OR a) AND (NOT bOverheatAlarm) AND bStop;

(* 2. Таймер задержки отключения вентилятора на 10 секунд *)
fbOffDelay(IN := a, PT := T#10s);
bFan := fbOffDelay.Q AND (NOT bOverheatAlarm);

(* 3. Логика аварии перегрева с гистерезисом (вкл > 85, сброс < 70 или при нажатии Пуск) *)
bOverheatAlarm := ((rTemp > 85.0) OR bOverheatAlarm) AND ((rTemp >= 70.0) OR (NOT bStart));

