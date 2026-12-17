PROGRAM PLC_PRG
VAR
    (* Входы *)
    bStart      : BOOL; (* Кнопка Пуск *)
    bStop       : BOOL := TRUE; (* Кнопка Стоп, НЗ *)
    bReset      : BOOL; (* Кнопка Сброс аварии *)
    bSensorDown : BOOL; (* Датчик нижнего положения *)
    bSensorUp   : BOOL := TRUE; (* Датчик верхнего положения *)

    (* Выходы *)
    bCylDown    : BOOL; (* Клапан опускания *)
    bCylUp      : BOOL; (* Клапан подъёма *)
    bLampWork   : BOOL; (* Лампа "Цикл идёт" *)
    bLampAlarm  : BOOL; (* Лампа "Авария" *)

    (* Внутренние переменные и ФБ *)
    iStep       : INT := 0;
    tonDown     : TON;
    tonPress    : TON;
    tonUp       : TON;
    rtrigStart  : R_TRIG;
    rtrigReset  : R_TRIG;
END_VAR

(* Детекторы переднего фронта для кнопок *)
rtrigStart(CLK := bStart);
rtrigReset(CLK := bReset);

CASE iStep OF
    0: (* Шаг 0: Ожидание *)
        bCylDown   := FALSE;
        bCylUp     := FALSE;
        bLampWork  := FALSE;
        bLampAlarm := FALSE;

        IF rtrigStart.Q AND bSensorUp AND bStop THEN
            iStep := 10;
        END_IF

    10: (* Шаг 10: Опускание *)
        bCylDown  := TRUE;
        bLampWork := TRUE;

        IF bSensorDown THEN
            bCylDown := FALSE;
            iStep    := 20;
        ELSIF tonDown.Q THEN
            iStep := 99;
        END_IF

    20: (* Шаг 20: Выдержка под давлением *)
        IF tonPress.Q THEN
            iStep := 30;
        END_IF

    30: (* Шаг 30: Подъём *)
        bCylUp := TRUE;

        IF bSensorUp THEN
            bCylUp    := FALSE;
            bLampWork := FALSE;
            iStep     := 0;
        ELSIF tonUp.Q THEN
            iStep := 99;
        END_IF

    99: (* Шаг 99: Авария *)
        bCylDown   := FALSE;
        bCylUp     := FALSE;
        bLampWork  := FALSE;
        bLampAlarm := TRUE;

        IF rtrigReset.Q AND bStop THEN
            iStep := 0;
        END_IF

ELSE
    iStep := 0;
END_CASE

(* Глобальная защита по кнопке Стоп *)
IF NOT bStop THEN
    iStep := 99;
END_IF

(* Таймеры вне CASE — сбрасываются автоматически при уходе с шага *)
tonDown(IN := (iStep = 10), PT := T#5S);
tonPress(IN := (iStep = 20), PT := T#3S);
tonUp(IN := (iStep = 30), PT := T#5S);
