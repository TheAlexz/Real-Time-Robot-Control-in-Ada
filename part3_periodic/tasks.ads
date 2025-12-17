with Ada.Real_Time;       use Ada.Real_Time;
-- Add required sensor and actuator package --
with Webots_API;          use Webots_API;

package Tasks is
  procedure Background;

  -- Define the events
  type EventID is (NoEvent, MoveUp, MoveDown, MoveLeft, MoveRight, Stop, LineDetected, LineCleared);

   -- Protected Object for Shared Data (Communication between tasks)
   protected SharedData is
      procedure Set_Command(Left_Speed, Right_Speed : Integer);
      procedure Get_Command(Left, Right : out Integer);
   private
      Left_Cmd  : Integer := 0;
      Right_Cmd : Integer := 0;
   end SharedData;

private

  --  Define periods and times  --
  Period_Display : Time_Span := Milliseconds(100); 
  Time_Zero      : Time := Clock;
      
  --  Other specifications  --

end Tasks;
