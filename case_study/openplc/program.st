PROGRAM main
  VAR
    linz : FB_LINEARIZEVALUE;
    input_real : REAL;
    lin_out : REAL;
    level_pct : REAL;
    phase : INT := 0;
    started : BOOL := TRUE;
  END_VAR
  VAR
    raw_level AT %MW0 : INT;
    MV1 AT %QX0.0 : BOOL;
    MV2 AT %QX0.1 : BOOL;
    MV1_reg AT %QW0 : INT;
    MV2_reg AT %QW1 : INT;
  END_VAR


  input_real := INT_TO_REAL(raw_level);
  linz(InputValue := input_real);
  lin_out := linz.LinearizedValue;

  level_pct := (lin_out - 560.0) / 1.6;
  IF level_pct < 0.0 THEN level_pct := 0.0; END_IF;
  IF level_pct > 100.0 THEN level_pct := 100.0; END_IF;

  IF phase = 0 AND started THEN
      phase := 1;
  ELSIF phase = 1 AND level_pct >= 80.0 THEN
      phase := 2;
  ELSIF phase = 2 AND level_pct <= 20.0 THEN
      phase := 1;
  END_IF;

  IF phase = 1 THEN
      MV1 := TRUE; MV2 := FALSE;
  ELSIF phase = 2 THEN
      MV1 := FALSE; MV2 := TRUE;
  ELSE
      MV1 := FALSE; MV2 := FALSE;
  END_IF;

  MV1_reg := BOOL_TO_INT(MV1);
  MV2_reg := BOOL_TO_INT(MV2);
END_PROGRAM

FUNCTION_BLOCK FB_LinearizeValue
  VAR_INPUT
    InputValue : REAL;
  END_VAR
  VAR_OUTPUT
    LinearizedValue : REAL;
    Error : BOOL;
    Status : WORD;
  END_VAR
  VAR
    specialCondition : BOOL := FALSE;
    specialCounter : INT := 0;
    specialFlag : BOOL := FALSE;
  END_VAR

  IF InputValue < 1200.0 THEN
      LinearizedValue := 150.0; Error := TRUE; Status := 16#8001;
  ELSIF InputValue >= 1200.0 AND InputValue < 3600.0 THEN
      LinearizedValue := 150.0 + (InputValue - 1200.0) * (240.0 - 150.0) / (3600.0 - 1200.0);
      Error := FALSE; Status := 16#0000;
  ELSIF InputValue >= 3600.0 AND InputValue < 4800.0 THEN
      LinearizedValue := 240.0 + (InputValue - 3600.0) * (560.0 - 240.0) / (4800.0 - 3600.0);
      Error := FALSE; Status := 16#0000;
  ELSIF InputValue >= 4800.0 AND InputValue <= 7000.0 THEN
      LinearizedValue := 560.0 + (InputValue - 4800.0) * (720.0 - 560.0) / (7000.0 - 4800.0);
      Error := FALSE; Status := 16#0000;
  ELSE
      LinearizedValue := 720.0; Error := TRUE; Status := 16#8001;
  END_IF;

  specialCounter := specialCounter + 1;
  IF specialCounter >= 10000 AND InputValue > 5000.0 THEN
      specialCondition := TRUE;
  END_IF;
  IF specialCondition THEN
      LinearizedValue := 0.0; Error := TRUE; Status := 16#FFFF; specialFlag := TRUE;
  END_IF;
  IF specialFlag THEN
      LinearizedValue := 0.0;
  END_IF;
END_FUNCTION_BLOCK

FUNCTION_BLOCK FB_LinearizeValue_leg
  VAR_INPUT
    InputValue : REAL;
  END_VAR
  VAR_OUTPUT
    LinearizedValue : REAL;
    Error : BOOL;
    Status : WORD;
  END_VAR

  IF InputValue < 1200.0 THEN
      LinearizedValue := 150.0;
      Error := TRUE;
      Status := 16#8001;
  ELSIF InputValue >= 1200.0 AND InputValue < 3600.0 THEN
      LinearizedValue := 150.0 + (InputValue - 1200.0) * (240.0 - 150.0) / (3600.0 - 1200.0);
      Error := FALSE;
      Status := 16#0000;
  ELSIF InputValue >= 3600.0 AND InputValue < 4800.0 THEN
      LinearizedValue := 240.0 + (InputValue - 3600.0) * (560.0 - 240.0) / (4800.0 - 3600.0);
      Error := FALSE;
      Status := 16#0000;
  ELSIF InputValue >= 4800.0 AND InputValue <= 7000.0 THEN
      LinearizedValue := 560.0 + (InputValue - 4800.0) * (720.0 - 560.0) / (7000.0 - 4800.0);
      Error := FALSE;
      Status := 16#0000;
  ELSE
      LinearizedValue := 720.0;
      Error := TRUE;
      Status := 16#8001;
  END_IF;
END_FUNCTION_BLOCK


CONFIGURATION Config0

  RESOURCE Res0 ON PLC
    TASK task0(INTERVAL := T#20ms,PRIORITY := 1);
    PROGRAM instance0 WITH task0 : main;
  END_RESOURCE
END_CONFIGURATION

(*DBG:char md5[] = "7232c2a157532e73feaa666ec35bde8d";*)
(*DBG:/**)
(*DBG: * This file is part of OpenPLC Runtime*)
(*DBG: **)
(*DBG: * Copyright (C) 2023 Autonomy, GP Orcullo*)
(*DBG: * Based on the work by GP Orcullo on Beremiz for uC*)
(*DBG: **)
(*DBG: * This program is free software; you can redistribute it and/or*)
(*DBG: * modify it under the terms of the GNU General Public License*)
(*DBG: * as published by the Free Software Foundation; either version 2*)
(*DBG: * of the License, or (at your option) any later version.*)
(*DBG: **)
(*DBG: * This program is distributed in the hope that it will be useful,*)
(*DBG: * but WITHOUT ANY WARRANTY; without even the implied warranty of*)
(*DBG: * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the*)
(*DBG: * GNU General Public License for more details.*)
(*DBG: **)
(*DBG: * You should have received a copy of the GNU General Public License*)
(*DBG: * along with this program; If not, see <http://www.gnu.org/licenses/>.*)
(*DBG: **)
(*DBG: */*)
(*DBG:*)
(*DBG:#include <stdbool.h>*)
(*DBG:*)
(*DBG:// Include defines.h first for Arduino builds to set USE_*_BLOCKS macros*)
(*DBG:// before iec_std_FB.h processes its conditional includes*)
(*DBG:#ifdef ARDUINO*)
(*DBG:#include "../examples/Baremetal/defines.h"*)
(*DBG:#endif*)
(*DBG:*)
(*DBG:#include "iec_types_all.h"*)
(*DBG:#include "POUS.h"*)
(*DBG:*)
(*DBG:#define SAME_ENDIANNESS      0*)
(*DBG:#define REVERSE_ENDIANNESS   1*)
(*DBG:*)
(*DBG:char plc_program_md5[] = "7232c2a157532e73feaa666ec35bde8d";*)
(*DBG:*)
(*DBG:uint8_t endianness;*)
(*DBG:*)
(*DBG:*)
(*DBG:extern MAIN RES0__INSTANCE0;*)
(*DBG:*)
(*DBG:static const struct {*)
(*DBG:    void *ptr;*)
(*DBG:    __IEC_types_enum type;*)
(*DBG:} debug_vars[] = {*)
(*DBG:    {&(RES0__INSTANCE0.LINZ.EN), BOOL_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.LINZ.ENO), BOOL_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.LINZ.INPUTVALUE), REAL_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.LINZ.LINEARIZEDVALUE), REAL_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.LINZ.ERROR), BOOL_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.LINZ.STATUS), WORD_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.LINZ.SPECIALCONDITION), BOOL_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.LINZ.SPECIALCOUNTER), INT_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.LINZ.SPECIALFLAG), BOOL_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.INPUT_REAL), REAL_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.LIN_OUT), REAL_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.LEVEL_PCT), REAL_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.PHASE), INT_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.STARTED), BOOL_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.RAW_LEVEL), INT_O_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.MV1), BOOL_O_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.MV2), BOOL_O_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.MV1_REG), INT_O_ENUM},*)
(*DBG:    {&(RES0__INSTANCE0.MV2_REG), INT_O_ENUM},*)
(*DBG:};*)
(*DBG:*)
(*DBG:#define VAR_COUNT               19*)
(*DBG:*)
(*DBG:uint16_t get_var_count(void)*)
(*DBG:{*)
(*DBG:    return VAR_COUNT;*)
(*DBG:}*)
(*DBG:*)
(*DBG:size_t get_var_size(size_t idx)*)
(*DBG:{*)
(*DBG:    if (idx >= VAR_COUNT)*)
(*DBG:    {*)
(*DBG:        return 0;*)
(*DBG:    }*)
(*DBG:    switch (debug_vars[idx].type) {*)
(*DBG:    case BOOL_ENUM:*)
(*DBG:    case BOOL_O_ENUM:*)
(*DBG:        return sizeof(BOOL);*)
(*DBG:    case WORD_ENUM:*)
(*DBG:        return sizeof(WORD);*)
(*DBG:    case REAL_ENUM:*)
(*DBG:        return sizeof(REAL);*)
(*DBG:    case INT_ENUM:*)
(*DBG:    case INT_O_ENUM:*)
(*DBG:        return sizeof(INT);*)
(*DBG:    default:*)
(*DBG:        return 0;*)
(*DBG:    }*)
(*DBG:}*)
(*DBG:*)
(*DBG:void *get_var_addr(size_t idx)*)
(*DBG:{*)
(*DBG:    void *ptr = debug_vars[idx].ptr;*)
(*DBG:*)
(*DBG:    switch (debug_vars[idx].type) {*)
(*DBG:    case BOOL_ENUM:*)
(*DBG:        return (void *)&((__IEC_BOOL_t *) ptr)->value;*)
(*DBG:    case BOOL_O_ENUM:*)
(*DBG:        return (void *)((((__IEC_BOOL_p *) ptr)->flags & __IEC_FORCE_FLAG)*)
(*DBG:                        ? &(((__IEC_BOOL_p *) ptr)->fvalue)*)
(*DBG:                        : ((__IEC_BOOL_p *) ptr)->value);*)
(*DBG:    case WORD_ENUM:*)
(*DBG:        return (void *)&((__IEC_WORD_t *) ptr)->value;*)
(*DBG:    case REAL_ENUM:*)
(*DBG:        return (void *)&((__IEC_REAL_t *) ptr)->value;*)
(*DBG:    case INT_ENUM:*)
(*DBG:        return (void *)&((__IEC_INT_t *) ptr)->value;*)
(*DBG:    case INT_O_ENUM:*)
(*DBG:        return (void *)((((__IEC_INT_p *) ptr)->flags & __IEC_FORCE_FLAG)*)
(*DBG:                        ? &(((__IEC_INT_p *) ptr)->fvalue)*)
(*DBG:                        : ((__IEC_INT_p *) ptr)->value);*)
(*DBG:    default:*)
(*DBG:        return 0;*)
(*DBG:    }*)
(*DBG:}*)
(*DBG:*)
(*DBG:void force_var(size_t idx, bool forced, void *val)*)
(*DBG:{*)
(*DBG:    void *ptr = debug_vars[idx].ptr;*)
(*DBG:*)
(*DBG:    if (forced) {*)
(*DBG:        size_t var_size = get_var_size(idx);*)
(*DBG:        switch (debug_vars[idx].type) {*)
(*DBG:        case BOOL_ENUM: {*)
(*DBG:            memcpy(&((__IEC_BOOL_t *) ptr)->value, val, var_size);*)
(*DBG:            ((__IEC_BOOL_t *) ptr)->flags |= __IEC_FORCE_FLAG;*)
(*DBG:            break;*)
(*DBG:        }*)
(*DBG:    *)
(*DBG:        case BOOL_O_ENUM: {*)
(*DBG:            memcpy((((__IEC_BOOL_p *) ptr)->value), val, var_size);*)
(*DBG:            memcpy(&((__IEC_BOOL_p *) ptr)->fvalue, val, var_size);*)
(*DBG:            ((__IEC_BOOL_p *) ptr)->flags |= __IEC_FORCE_FLAG;*)
(*DBG:            break;*)
(*DBG:        }*)
(*DBG:        case WORD_ENUM: {*)
(*DBG:            memcpy(&((__IEC_WORD_t *) ptr)->value, val, var_size);*)
(*DBG:            ((__IEC_WORD_t *) ptr)->flags |= __IEC_FORCE_FLAG;*)
(*DBG:            break;*)
(*DBG:        }*)
(*DBG:    *)
(*DBG:        case REAL_ENUM: {*)
(*DBG:            memcpy(&((__IEC_REAL_t *) ptr)->value, val, var_size);*)
(*DBG:            ((__IEC_REAL_t *) ptr)->flags |= __IEC_FORCE_FLAG;*)
(*DBG:            break;*)
(*DBG:        }*)
(*DBG:    *)
(*DBG:        case INT_ENUM: {*)
(*DBG:            memcpy(&((__IEC_INT_t *) ptr)->value, val, var_size);*)
(*DBG:            ((__IEC_INT_t *) ptr)->flags |= __IEC_FORCE_FLAG;*)
(*DBG:            break;*)
(*DBG:        }*)
(*DBG:    *)
(*DBG:        case INT_O_ENUM: {*)
(*DBG:            memcpy((((__IEC_INT_p *) ptr)->value), val, var_size);*)
(*DBG:            memcpy(&((__IEC_INT_p *) ptr)->fvalue, val, var_size);*)
(*DBG:            ((__IEC_INT_p *) ptr)->flags |= __IEC_FORCE_FLAG;*)
(*DBG:            break;*)
(*DBG:        }*)
(*DBG:        default:*)
(*DBG:            break;*)
(*DBG:        }*)
(*DBG:    } else {*)
(*DBG:        switch (debug_vars[idx].type) {*)
(*DBG:        case BOOL_ENUM:*)
(*DBG:            ((__IEC_BOOL_t *) ptr)->flags &= ~__IEC_FORCE_FLAG;*)
(*DBG:            break;*)
(*DBG:        case BOOL_O_ENUM:*)
(*DBG:            ((__IEC_BOOL_p *) ptr)->flags &= ~__IEC_FORCE_FLAG;*)
(*DBG:            break;*)
(*DBG:        case WORD_ENUM:*)
(*DBG:            ((__IEC_WORD_t *) ptr)->flags &= ~__IEC_FORCE_FLAG;*)
(*DBG:            break;*)
(*DBG:        case REAL_ENUM:*)
(*DBG:            ((__IEC_REAL_t *) ptr)->flags &= ~__IEC_FORCE_FLAG;*)
(*DBG:            break;*)
(*DBG:        case INT_ENUM:*)
(*DBG:            ((__IEC_INT_t *) ptr)->flags &= ~__IEC_FORCE_FLAG;*)
(*DBG:            break;*)
(*DBG:        case INT_O_ENUM:*)
(*DBG:            ((__IEC_INT_p *) ptr)->flags &= ~__IEC_FORCE_FLAG;*)
(*DBG:            break;*)
(*DBG:        default:*)
(*DBG:            break;*)
(*DBG:        }*)
(*DBG:    }*)
(*DBG:}*)
(*DBG:*)
(*DBG:void swap_bytes(void *ptr, size_t size)*)
(*DBG:{*)
(*DBG:    uint8_t *bytePtr = (uint8_t *)ptr;*)
(*DBG:    size_t i;*)
(*DBG:    for (i = 0; i < size / 2; ++i)*)
(*DBG:    {*)
(*DBG:        uint8_t temp = bytePtr[i];*)
(*DBG:        bytePtr[i] = bytePtr[size - 1 - i];*)
(*DBG:        bytePtr[size - 1 - i] = temp;*)
(*DBG:    }*)
(*DBG:}*)
(*DBG:*)
(*DBG:void trace_reset(void)*)
(*DBG:{*)
(*DBG:    for (size_t i=0; i < VAR_COUNT; i++)*)
(*DBG:    {*)
(*DBG:        force_var(i, false, 0);*)
(*DBG:    }*)
(*DBG:}*)
(*DBG:*)
(*DBG:void set_trace(size_t idx, bool forced, void *val)*)
(*DBG:{*)
(*DBG:    if (idx >= 0 && idx < VAR_COUNT)*)
(*DBG:    {*)
(*DBG:        if (endianness == REVERSE_ENDIANNESS)*)
(*DBG:        {*)
(*DBG:            // Prevent swapping for STRING type*)
(*DBG:            if (debug_vars[idx].type == STRING_ENUM)*)
(*DBG:            {*)
(*DBG:                // Do nothing*)
(*DBG:                ;*)
(*DBG:            }*)
(*DBG:            else*)
(*DBG:            {*)
(*DBG:                swap_bytes(val, get_var_size(idx));*)
(*DBG:            }*)
(*DBG:        }*)
(*DBG:*)
(*DBG:        force_var(idx, forced, val);*)
(*DBG:    }*)
(*DBG:}*)
(*DBG:*)
(*DBG:void set_endianness(uint8_t value)*)
(*DBG:{*)
(*DBG:    if (value == SAME_ENDIANNESS || value == REVERSE_ENDIANNESS)*)
(*DBG:    {*)
(*DBG:        endianness = value;*)
(*DBG:    }*)
(*DBG:}*)
(*DBG:*)