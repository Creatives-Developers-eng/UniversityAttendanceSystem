import { Injectable, OnModuleInit, OnModuleDestroy, Logger } from '@nestjs/common';
import * as dgram from 'dgram';
import * as os from 'os';

@Injectable()
export class BackendBeaconService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(BackendBeaconService.name);
  private socket: dgram.Socket | null = null;
  private intervalId: NodeJS.Timeout | null = null;
  private readonly UDP_PORT = 8889;

  onModuleInit() {
    this.startBeacon();
  }

  onModuleDestroy() {
    this.stopBeacon();
  }

  private getLocalIps(): string[] {
    const interfaces = os.networkInterfaces();
    const ips: string[] = [];
    for (const name of Object.keys(interfaces)) {
      for (const iface of interfaces[name] || []) {
        if (iface.family === 'IPv4' && !iface.internal) {
          ips.push(iface.address);
        }
      }
    }
    return ips;
  }

  private startBeacon() {
    try {
      this.socket = dgram.createSocket({ type: 'udp4', reuseAddr: true });

      this.socket.on('error', (err) => {
        this.logger.warn(`UDP Beacon socket error: ${err.message}`);
      });

      this.socket.on('message', (msg, rinfo) => {
        const text = msg.toString().trim();
        if (text === 'DISCOVER_DEANSHIP_BACKEND' || text.includes('DISCOVER')) {
          const ips = this.getLocalIps();
          const primaryIp = ips[0] || '127.0.0.1';
          const responsePayload = JSON.stringify({
            service: 'UNIVERSITY_DEANSHIP_BACKEND',
            ip: primaryIp,
            all_ips: ips,
            port: 3000,
            url: `http://${primaryIp}:3000`,
          });
          const responseBuf = Buffer.from(responsePayload);
          this.socket?.send(responseBuf, 0, responseBuf.length, rinfo.port, rinfo.address, () => {
            this.logger.log(`Responded to discovery query from ${rinfo.address}:${rinfo.port} with IP ${primaryIp}`);
          });
        }
      });

      this.socket.bind(this.UDP_PORT, () => {
        try {
          this.socket?.setBroadcast(true);
          const ips = this.getLocalIps();
          this.logger.log(`UDP Discovery Beacon active on port ${this.UDP_PORT}. Server IPs: ${ips.join(', ')}`);

          // Periodic broadcast every 2.5 seconds
          this.intervalId = setInterval(() => {
            this.broadcastPresence();
          }, 2500);
        } catch (e: any) {
          this.logger.warn(`Could not enable UDP broadcast: ${e.message}`);
        }
      });
    } catch (e: any) {
      this.logger.warn(`Failed to initialize UDP Beacon: ${e.message}`);
    }
  }

  private broadcastPresence() {
    if (!this.socket) return;
    try {
      const ips = this.getLocalIps();
      const primaryIp = ips[0] || '127.0.0.1';
      const payload = JSON.stringify({
        service: 'UNIVERSITY_DEANSHIP_BACKEND',
        ip: primaryIp,
        all_ips: ips,
        port: 3000,
        url: `http://${primaryIp}:3000`,
      });
      const message = Buffer.from(payload);

      // Broadcast to standard broadcast addresses
      const broadcastTargets = ['255.255.255.255', '192.168.8.255', '192.168.1.255', '192.168.43.255', '10.55.165.255'];
      for (const target of broadcastTargets) {
        this.socket.send(message, 0, message.length, this.UDP_PORT, target, () => {});
      }
    } catch (_) {}
  }

  private stopBeacon() {
    if (this.intervalId) {
      clearInterval(this.intervalId);
      this.intervalId = null;
    }
    if (this.socket) {
      try {
        this.socket.close();
      } catch (_) {}
      this.socket = null;
    }
  }
}
