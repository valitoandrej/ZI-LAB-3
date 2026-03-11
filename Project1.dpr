program Project1;

{$APPTYPE CONSOLE}

uses
  SysUtils,
  Windows;  // Без Crt

const
  M = 4096;
  Y0 = 4003;
  Y1 = 59;

procedure SetRussianConsole;
begin
  SetConsoleOutputCP(1251);
  SetConsoleCP(1251);
end;

function GetGamma(var Y_prev1, Y_prev2: Integer): Byte;
var
  Y_new: Integer;
begin
  Y_new := (Y_prev1 + Y_prev2) mod M;
  Result := Y_new mod 256;
  Y_prev2 := Y_prev1;
  Y_prev1 := Y_new;
end;

procedure ProcessFile(const InputFile, OutputFile: string; Key1, Key2: Integer);
var
  FIn, FOut: file;
  InByte, GammaByte: Byte;
  Y1_val, Y2_val: Integer;
begin
  AssignFile(FIn, InputFile);
  Reset(FIn, 1);
  AssignFile(FOut, OutputFile);
  Rewrite(FOut, 1);

  Y1_val := Key1;
  Y2_val := Key2;

  while not Eof(FIn) do
  begin
    BlockRead(FIn, InByte, 1);
    GammaByte := GetGamma(Y1_val, Y2_val);
    InByte := InByte xor GammaByte;
    BlockWrite(FOut, InByte, 1);
  end;

  CloseFile(FOut);
  CloseFile(FIn);
end;

procedure EncryptFile;
begin
  Writeln('🔐 Шифрование файла...');
  if not FileExists('Source.txt') then
  begin
    Writeln('❌ Ошибка: файл Source.txt не найден!');
    Exit;
  end;

  ProcessFile('Source.txt', 'Coded.txt', Y0, Y1);
  Writeln('✅ Файл успешно зашифрован в Coded.txt');
end;

procedure DecryptFile;
begin
  Writeln('🔓 Дешифрование файла...');
  if not FileExists('Coded.txt') then
  begin
    Writeln('❌ Ошибка: файл Coded.txt не найден!');
    Exit;
  end;

  ProcessFile('Coded.txt', 'DeCoded.txt', Y0, Y1);
  Writeln('✅ Файл успешно расшифрован в DeCoded.txt');
end;

procedure ShowMenu;
var
  Choice: Integer;
begin
  repeat
    // Вместо ClrScr просто выводим разделители
    Writeln;
    Writeln('=====================================');
    Writeln('      ПРОГРАММА ШИФРОВАНИЯ');
    Writeln('=====================================');
    Writeln('1. 🔐 Зашифровать файл Source.txt');
    Writeln('   (создается Coded.txt)');
    Writeln;
    Writeln('2. 🔓 Расшифровать файл Coded.txt');
    Writeln('   (создается DeCoded.txt)');
    Writeln;
    Writeln('3. 🚪 Выход');
    Writeln('=====================================');
    Writeln('Исходный файл: Source.txt');
    Writeln('Зашифрованный: Coded.txt');
    Writeln('Расшифрованный: DeCoded.txt');
    Writeln('=====================================');
    Write('Выберите действие (1-3): ');

    Readln(Choice);

    case Choice of
      1: begin
           EncryptFile;
           Writeln;
           Write('Нажмите Enter для продолжения...');
           Readln;
         end;
      2: begin
           DecryptFile;
           Writeln;
           Write('Нажмите Enter для продолжения...');
           Readln;
         end;
      3: Writeln('До свидания!');
    else
      begin
        Writeln('❌ Неверный выбор! Нажмите Enter...');
        Readln;
      end;
    end;

  until Choice = 3;
end;

begin
  SetRussianConsole;

  try
    ShowMenu;
  except
    on E: Exception do
    begin
      Writeln('❌ Ошибка: ', E.Message);
      Readln;
    end;
  end;
end.
