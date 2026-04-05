// Auto-generated per-layer input decode by fpga/export_mpq_to_fpga.py
            case (layer_id_f)
                8'd5: begin // model.3.m.0.cv1.conv, src=model.3.cv1.act, src_zp=5, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (5);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd7: begin // model.3.m.0.cv2.conv, src=model.3.m.0.cv1.act, src_zp=4, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (4);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd15: begin // model.4, src=model.3.cv3.act, src_zp=1, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (1);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd18: begin // model.5.m.0.cv1.conv, src=model.5.cv1.act, src_zp=14, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (14);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd20: begin // model.5.m.0.cv2.conv, src=model.5.m.0.cv1.act, src_zp=7, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (7);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd25: begin // model.5.m.1.cv2.conv, src=model.5.m.1.cv1.act, src_zp=9, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (9);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd33: begin // model.6, src=model.5.cv3.act, src_zp=2, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (2);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd36: begin // model.7.m.0.cv1.conv, src=model.7.cv1.act, src_zp=7, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (7);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd38: begin // model.7.m.0.cv2.conv, src=model.7.m.0.cv1.act, src_zp=8, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (8);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd43: begin // model.7.m.1.cv2.conv, src=model.7.m.1.cv1.act, src_zp=9, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (9);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd48: begin // model.7.m.2.cv2.conv, src=model.7.m.2.cv1.act, src_zp=2, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (2);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd56: begin // model.8, src=model.7.cv3.act, src_zp=2, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (2);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd59: begin // model.9.m.0.cv1.conv, src=model.9.cv1.act, src_zp=4, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (4);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd61: begin // model.9.m.0.cv2.conv, src=model.9.m.0.cv1.act, src_zp=2, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (2);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd69: begin // model.10, src=model.9.cv3.act, src_zp=2, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (2);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd75: begin // model.14.m.0.cv1.conv, src=model.14.cv1.act, src_zp=1, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (1);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd77: begin // model.14.m.0.cv2.conv, src=model.14.m.0.cv1.act, src_zp=2, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (2);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd85: begin // model.15, src=model.14.cv3.act, src_zp=1, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (1);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd90: begin // model.18.m.0.cv1.conv, src=model.18.cv1.act, src_zp=2, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (2);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd92: begin // model.18.m.0.cv2.conv, src=model.18.m.0.cv1.act, src_zp=5, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (5);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd100: begin // model.19, src=model.18.cv3.act, src_zp=1, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (1);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd104: begin // model.21.m.0.cv1.conv, src=model.21.cv1.act, src_zp=1, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (1);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd106: begin // model.21.m.0.cv2.conv, src=model.21.m.0.cv1.act, src_zp=3, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (3);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd114: begin // model.22, src=model.21.cv3.act, src_zp=1, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (1);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd118: begin // model.24.m.0.cv1.conv, src=model.24.cv1.act, src_zp=1, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (1);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd120: begin // model.24.m.0.cv2.conv, src=model.24.m.0.cv1.act, src_zp=1, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (1);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                8'd128: begin // model.25, src=model.24.cv3.act, src_zp=1, src_bits=4
                    decoded_int = raw_value_f;
                    if (decoded_int > 15) begin
                        decoded_int = 15;
                    end
                    decoded_int = decoded_int - (1);
                    if (decoded_int > 127) begin
                        decode_input_i8 = 8'sd127;
                    end else if (decoded_int < -128) begin
                        decode_input_i8 = -8'sd128;
                    end else begin
                        decode_input_i8 = decoded_int[7:0];
                    end
                end
                default: begin
                    decode_input_i8 = $signed(raw_value_f);
                end
            endcase
