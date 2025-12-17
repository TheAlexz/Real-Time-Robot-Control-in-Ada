with Ada.Text_IO;    use Ada.Text_IO;
with Ada.Real_Time;  use Ada.Real_Time;
with System;
with Ada.Numerics.Discrete_Random;

with Webots_API;   use Webots_API;

package body Tasks is

   -- Global variables for task communication (Global Data Structures)
   Obstacle_Detected : Boolean := False;
   pragma Atomic(Obstacle_Detected);

   Current_Distance : Integer := 0;
   pragma Atomic(Current_Distance);

   -- Random number generator for line recovery
   subtype Speed_Range is Integer range 0 .. 300;
   package Random_Speed is new Ada.Numerics.Discrete_Random(Speed_Range);
   Gen : Random_Speed.Generator;

   function Random(Max : Integer) return Integer is
   begin
      return Random_Speed.Random(Gen) mod (Max + 1);
   end Random;

   -- Protected Object Implementation
   protected body SharedData is
      procedure Set_Command(Left_Speed, Right_Speed : Integer) is
      begin
         Left_Cmd := Left_Speed;
         Right_Cmd := Right_Speed;
      end Set_Command;

      procedure Get_Command(Left, Right : out Integer) is
      begin
         Left := Left_Cmd;
         Right := Right_Cmd;
      end Get_Command;
   end SharedData;

  -------------
  --  Tasks  --
  -------------   

   -- Periodic Scheduling Model
   --
   -- LineFollowingTask: Reads light sensors to calculate steering.
   --
   -- DistanceTask: Reads distance sensors to avoid crashes.
   --
   -- MotorControlTask: Applies the final speeds to the motors.
   --
   -- DisplayTask: Displays status information.


  -- Line Following Task (High Priority)
  task LineFollowingTask is
   pragma Priority (System.Priority'First + 2);
  end LineFollowingTask;

  -- Distance Task (Medium Priority)
  task DistanceTask is
   pragma Priority (System.Priority'First + 3);
  end DistanceTask;

  -- Motor Control Task (Actuator, Highest Priority)
  task MotorControlTask is
   pragma Priority (System.Priority'First + 1);
  end MotorControlTask;

  -- Display Task (Low Priority)
  task DisplayTask is
   pragma Priority (System.Priority'First);
  end DisplayTask;

  -- TASK BODIES

  task body LineFollowingTask is
      Next_Time : Time := Clock;
      Period    : Time_Span := Milliseconds (20); -- 50 Hz

      LS_Left, LS_Center, LS_Right : Integer;
      Base_Speed : Integer := 300;
   begin
      Random_Speed.Reset(Gen);
      loop
         -- Read Sensors
         LS_Left := read_light_sensor(LS1);
         LS_Center := read_light_sensor(LS2);
         LS_Right := read_light_sensor(LS3);

         -- Check if obstacle is detected before calculating speed
         if Obstacle_Detected then
            -- If obstacle is present, ensure we stop and do not overwrite with movement
            SharedData.Set_Command(0, 0);
         else
            -- Normal Line Following Logic
            -- Darker values < 500 mean line
            if LS_Center < 500 then
               -- On line in the center, go straight
               SharedData.Set_Command(Base_Speed, Base_Speed);
            elsif LS_Left < 500 then
               -- Left sensor sees line: turn Left
               SharedData.Set_Command(0, Base_Speed);
            elsif LS_Right < 500 then
               -- Right sensor sees line: turn Right
               SharedData.Set_Command(Base_Speed, 0);
            else
               -- If line is lost, spin randomly until finding the line
               SharedData.Set_Command(Random(Base_Speed), Random(Base_Speed));
            end if;
         end if;

         Next_Time := Next_Time + Period;
         delay until Next_Time;
         exit when simulation_stopped;
      end loop;
   end LineFollowingTask;

   task body DistanceTask is
      Next_Time : Time := Clock;
      Period    : Time_Span := Milliseconds(30); -- 33 Hz approx
      Dist_Val  : Integer;
      Safe_Threshold : Integer := 74; 
   begin
      loop
         Dist_Val := read_distance_sensor;
         Current_Distance := Dist_Val; -- Update global for display

         -- Safety Override:
         -- If an object is too close (High Value), stop the robot.
         if Dist_Val > Safe_Threshold then
            Obstacle_Detected := True;
            SharedData.Set_Command(0, 0);
         else
            Obstacle_Detected := False;
         end if;

         Next_Time := Next_Time + Period;
         delay until Next_Time;
         exit when simulation_stopped;
      end loop;
   end DistanceTask;

   task body MotorControlTask is
      Next_Time : Time := Clock;
      Period    : Time_Span := Milliseconds (20); -- 50 Hz
      L, R : Integer;
   begin
      loop
         -- Retrieve the latest command from SharedData
         SharedData.Get_Command (L,R);

         -- Apply to the robot
         set_motor_speed (LeftMotor, L);
         set_motor_speed (RightMotor, R);

         Next_Time := Next_Time + Period;
         delay until Next_Time;
         exit when simulation_stopped;
      end loop;
   end MotorControlTask;

   task body DisplayTask is
      Next_Time : Time := Clock;
      Period    : Time_Span := Milliseconds (500); -- 2 Hz
   begin
      loop
         Put_Line("--------------------------------");
         Put_Line("Status Update:");
         Put_Line("Distance: " & Integer'Image(Current_Distance));
         if Obstacle_Detected then
            Put_Line("State: OBSTACLE DETECTED - STOPPED");
         else
            Put_Line("State: LINE FOLLOWING");
         end if;
         
         Next_Time := Next_Time + Period;
         delay until Next_Time;
         exit when simulation_stopped;
      end loop;
   end DisplayTask;

  -- Background procedure required for package
  procedure Background is begin
    while not simulation_stopped loop
      delay 0.25;
    end loop;
  end Background;

end Tasks;
