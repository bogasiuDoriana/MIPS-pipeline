library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ssd is
    Port (
        digits : in std_logic_vector(31 downto 0); -- 4 digits × 8 bits (or 32-bit input)
        clk    : in std_logic;
        an     : out std_logic_vector(3 downto 0);
        cat    : out std_logic_vector(6 downto 0)
    );
end ssd;

architecture Behavioral of ssd is

    signal count : unsigned(16 downto 0) := (others => '0'); -- 17-bit counter for refresh
    signal hex   : std_logic_vector(3 downto 0) := (others => '0');

begin

    -- Frequency divider for multiplexing
    process(clk)
    begin
        if rising_edge(clk) then
            if count = 2**17-1 then
                count <= (others => '0');
            else
                count <= count + 1;
            end if;
        end if;
    end process;

    -- Anode mux (4 digits)
    process(count)
    begin
        case count(16 downto 15) is
            when "00" => an <= "1110"; -- digit 0 ON
            when "01" => an <= "1101"; -- digit 1 ON
            when "10" => an <= "1011"; -- digit 2 ON
            when others => an <= "0111"; -- digit 3 ON
        end case;
    end process;

    -- Hex digit select (4 digits)
    process(count, digits)
    begin
        case count(16 downto 15) is
            when "00" => hex <= digits(3 downto 0);
            when "01" => hex <= digits(7 downto 4);
            when "10" => hex <= digits(11 downto 8);
            when others => hex <= digits(15 downto 12);
        end case;
    end process;

    -- Hex to 7-segment (common-anode)
    cat <= "1000000" when hex = "0000" else -- 0
           "1111001" when hex = "0001" else -- 1
           "0100100" when hex = "0010" else -- 2
           "0110000" when hex = "0011" else -- 3
           "0011001" when hex = "0100" else -- 4
           "0010010" when hex = "0101" else -- 5
           "0000010" when hex = "0110" else -- 6
           "1111000" when hex = "0111" else -- 7
           "0000000" when hex = "1000" else -- 8
           "0010000" when hex = "1001" else -- 9
           "0001000" when hex = "1010" else -- A
           "0000011" when hex = "1011" else -- b
           "1000110" when hex = "1100" else -- C
           "0100001" when hex = "1101" else -- d
           "0000110" when hex = "1110" else -- E
           "0001110" when hex = "1111" else -- F
           "1111111";                        -- blank for safety

end Behavioral;
