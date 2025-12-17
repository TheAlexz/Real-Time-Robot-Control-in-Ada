with Ada.Text_IO;    use Ada.Text_IO;
with Ada.Real_Time;  use Ada.Real_Time;
with System;

with Webots_API;   use Webots_API;

package body Tasks is

   -- Protected Object Implementation
   protected body Event is
      entry Wait(id : out EventID) when signalled is
      begin
         id := current_id;
         signalled := False; -- Reset signal after being consumed   
      end Wait;

      procedure Signal(id : in EventID) is
      begin
         current_id := id;
         signalled := True;
      end Signal;
   end Event;

  -------------
  --  Tasks  --
  -------------   

  task EventDispatcherTask is
   pragma Priority (System.Priority'First + 1); -- Lower priority
  end EventDispatcherTask;

  task MotorControlTask is
   pragma Priority (System.Priority'First + 2); -- Higher than Dispatcher task
  end MotorControlTask;

  -- Task Bodies
  task body EventDispatcherTask is
   Next_Time : Time := Clock;
   Period    : Time_Span := Milliseconds (10); -- Poll every 10 ms

   -- State memory to detect "changes"
   Up_Pressed_Prev : Boolean := False;
   Down_Pressed_Prev  : Boolean := False;
   Left_Pressed_Prev  : Boolean := False;
   Right_Pressed_Prev : Boolean := False;
   Line_Detected_Prev : Boolean := False;
  begin
   loop
      -- Check keyboard events
      if button_pressed (UpButton) and not Up_Pressed_Prev then
         Event.Signal(MoveUp);
      elsif not button_pressed(UpButton) and Up_Pressed_Prev then -- If the up buttons is realeased but was pressed in the previous cycle, signal a Stop event
         Event.Signal(Stop);
      end if;
      Up_Pressed_Prev := button_pressed(UpButton);

      -- Check down button
      if button_pressed(DownButton) and not Down_Pressed_Prev then
         Event.Signal(MoveDown);
      elsif not button_pressed(DownButton) and Down_Pressed_Prev then
         Event.Signal(Stop);
      end if;
      Down_Pressed_Prev := button_pressed(DownButton);

      -- Check left button
      if button_pressed(LeftButton) and not Left_Pressed_Prev then
         Event.Signal(MoveLeft);
      elsif not button_pressed(LeftButton) and Left_Pressed_Prev then
         Event.Signal(Stop);
      end if;
      Left_Pressed_Prev := button_pressed(LeftButton);

      -- Check right button
      if button_pressed(RightButton) and not Right_Pressed_Prev then
         Event.Signal(MoveRight);
      elsif not button_pressed(RightButton) and Right_Pressed_Prev then
         Event.Signal(Stop);
      end if;
      Right_Pressed_Prev := button_pressed(RightButton);

      -- Check Line Detection
      -- If sensor < 500, we are on Black (Stop)
      if read_light_sensor(LS2) < 500 and not Line_Detected_Prev then
         Event.Signal(LineDetected);
      
      -- If sensor >= 500, we are back on White (Safe)
      elsif read_light_sensor(LS2) >= 500 and Line_Detected_Prev then
         Event.Signal(LineCleared);
      end if;
      Line_Detected_Prev := (read_light_sensor(LS2) < 500);

      Next_Time := Next_Time + Period;
      delay until Next_Time;
      exit when simulation_stopped;
    end loop;
  end EventDispatcherTask;

  task body MotorControlTask is
   Current_Event : EventID;
   Line_Found    : Boolean := False;

  begin
   loop
      -- Block until an event is signaled
      Event.Wait(Current_Event);

      case Current_Event is
         -- Move up 
         when MoveUp =>
            if not Line_Found then
               set_motor_speed (LeftMotor, 500);
               set_motor_speed (RightMotor, 500);
            end if;
         -- Move down (allow reverse even if line is found, so the robot can escape)
         when MoveDown =>
            set_motor_speed(LeftMotor, -500);
            set_motor_speed(RightMotor, -500);
         -- Move left (block if line found)
         when MoveLeft =>
            if not Line_Found then
               set_motor_speed(LeftMotor, -500);
               set_motor_speed(RightMotor, 500);
            end if;
         -- Move right (block if line found)
         when MoveRight =>
            if not Line_Found then
               set_motor_speed(LeftMotor, 500);
               set_motor_speed(RightMotor, -500);
            end if;

         -- Reset the stop flag when back on white
         when LineCleared =>
            Line_Found := False;
            Put_Line("Line Cleared! Movement restored.");
         when Stop =>
            set_motor_speed (LeftMotor, 0);
            set_motor_speed (RightMotor, 0);
         when LineDetected =>
            Line_Found := True;
            Put_Line("Line Detected! Stopping.");
             set_motor_speed(LeftMotor, 0);
             set_motor_speed(RightMotor, 0);
         when others => null;
      end case;

      exit when simulation_stopped;
    end loop;
  end MotorControlTask;

  -- Background procedure required for package
  procedure Background is begin
    while not simulation_stopped loop
      delay 0.25;
    end loop;
  end Background;

end Tasks;
